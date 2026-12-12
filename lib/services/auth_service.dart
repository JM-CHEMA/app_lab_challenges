import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/app_config.dart';

/// Manages JWT authentication and secure offline session recovery.
class AuthService {
  final _storage = const FlutterSecureStorage();

  static const _key = 'jwt_access_token';
  static const _profileKey = 'jwt_cached_profile';

  /// Authenticates the user and stores the access token securely.
  Future<bool> login(String username, String password) async {
    final response = await http
        .post(
          Uri.parse('${AppConfig.apiBaseUrl}/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'username': username,
            'password': password,
            'expiresInMins': 60,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) return false;

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final token = (data['accessToken'] ?? data['token']) as String?;

    if (token == null || token.isEmpty) return false;

    await _storage.delete(key: _profileKey);
    await _storage.write(key: _key, value: token);

    return true;
  }

  /// Checks the expiration date of the stored JWT.
  bool _isTokenValid(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return false;

      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      ) as Map<String, dynamic>;

      final expiration = payload['exp'];

      if (expiration is! num) return false;

      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      return expiration > now;
    } catch (_) {
      return false;
    }
  }

  /// Validates the session online or restores a cached profile offline.
  Future<Map<String, dynamic>?> fetchCurrentUser() async {
    final token = await _storage.read(key: _key);

    if (token == null) return null;

    if (!_isTokenValid(token)) {
      await logout();
      return null;
    }

    late final http.Response response;

    try {
      response = await http
          .get(
            Uri.parse('${AppConfig.apiBaseUrl}/auth/me'),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      return _restoreOfflineProfile(token);
    } on http.ClientException {
      return _restoreOfflineProfile(token);
    }

    if (response.statusCode == 401) {
      await logout();
      return null;
    }

    if (response.statusCode != 200) {
      throw Exception('Profile unavailable');
    }

    final profile = jsonDecode(response.body) as Map<String, dynamic>;

    await _storage.write(key: _profileKey, value: jsonEncode(profile));

    return profile;
  }

  /// Restores a previously validated profile when the network is unavailable.
  Future<Map<String, dynamic>?> _restoreOfflineProfile(String token) async {
    if (!_isTokenValid(token)) {
      await logout();
      return null;
    }

    final cached = await _storage.read(key: _profileKey);

    if (cached == null) {
      throw Exception('No offline session available');
    }

    try {
      return jsonDecode(cached) as Map<String, dynamic>;
    } catch (_) {
      await _storage.delete(key: _profileKey);
      throw Exception('Invalid cached profile');
    }
  }

  /// Removes the access token and cached profile.
  Future<void> logout() async {
    await _storage.delete(key: _key);
    await _storage.delete(key: _profileKey);
  }
}
