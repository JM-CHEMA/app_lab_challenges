import 'package:flutter/material.dart';

/// Centralizes the marketplace visual identity.
class AppTheme {
  static ThemeData build(Brightness brightness) {
    final dark = brightness == Brightness.dark;

    final scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xFF163D32),
          brightness: brightness,
        ).copyWith(
          surface: dark ? const Color(0xFF202522) : Colors.white,
          onSurface: dark ? const Color(0xFFF6F7F5) : const Color(0xFF141714),
          onSurfaceVariant: dark
              ? const Color(0xFFA0A7A2)
              : const Color(0xFF737873),
          surfaceContainerLow: dark
              ? const Color(0xFF171B19)
              : const Color(0xFFF5F5F3),
          outlineVariant: dark
              ? const Color(0xFF343A36)
              : const Color(0xFFE5E7E5),
          primary: dark ? const Color(0xFFA9D5BF) : const Color(0xFF163D32),
        );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: 'Inter',
    );

    return base.copyWith(
      textTheme: base.textTheme
          .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface)
          .copyWith(
            headlineMedium: TextStyle(
              color: scheme.onSurface,
              fontSize: 30,
              fontWeight: FontWeight.w400,
              letterSpacing: -1.1,
            ),
            titleLarge: TextStyle(
              color: scheme.onSurface,
              fontSize: 21,
              fontWeight: FontWeight.w500,
              letterSpacing: -.5,
            ),
            bodyMedium: TextStyle(
              fontSize: 13,
              height: 1.45,
              color: scheme.onSurfaceVariant,
            ),
          ),
      scaffoldBackgroundColor: scheme.surface,
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        fillColor: scheme.surfaceContainerLow,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        elevation: 0,
      ),
    );
  }
}
