import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Stores public catalog responses, never credentials.
class CacheService {
  Future<void> save(String key, Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      key,
      jsonEncode({'data': data, 'cachedAt': DateTime.now().toIso8601String()}),
    );
  }

  Future<Map<String, dynamic>?> read(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) return null;
    try {
      final value = jsonDecode(raw) as Map<String, dynamic>;
      final stamp = value['cachedAt'] ?? value['time'];
      if (stamp is! String ||
          DateTime.tryParse(stamp) == null ||
          value['data'] is! Map) {
        return null;
      }
      return {...value, 'time': stamp, 'cachedAt': stamp};
    } catch (_) {
      return null;
    }
  }
}
