import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeSettings {
  static final mode = ValueNotifier<ThemeMode>(ThemeMode.system);
  static Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final dark = prefs.getBool('market_dark_mode');
    if (dark != null) mode.value = dark ? ThemeMode.dark : ThemeMode.light;
  }

  static Future<void> setDark(bool dark) async {
    mode.value = dark ? ThemeMode.dark : ThemeMode.light;
    await (await SharedPreferences.getInstance()).setBool(
      'market_dark_mode',
      dark,
    );
  }
}
