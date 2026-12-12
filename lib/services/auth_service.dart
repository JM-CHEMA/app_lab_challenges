import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/app_config.dart';

/// Manages JWT authentication without logging credentials.
class AuthService {
  final _storage = const FlutterSecureStorage();
  static const _key = 'jwt_access_token';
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
    final token = (jsonDecode(response.body) as Map)['accessToken'] as String?;
    if (token == null || token.isEmpty) return false;
    await _storage.write(key: _key, value: token);
    return true;
  }

  Future<Map<String, dynamic>?> fetchCurrentUser() async {
    final token = await _storage.read(key: _key);
    if (token == null) return null;
    final response = await http
        .get(
          Uri.parse('${AppConfig.apiBaseUrl}/auth/me'),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 401) {
      await logout();
      return null;
    }
    if (response.statusCode != 200) throw Exception('Profile unavailable');
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<void> logout() => _storage.delete(key: _key);
}
