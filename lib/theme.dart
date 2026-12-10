import 'package:flutter/material.dart';

/// HookCast brand palette (from the brand board).
class HC {
  static const deepOcean = Color(0xFF0B2A3A);
  static const panel = Color(0xFF0E4252);
  static const teal = Color(0xFF12A3B5);
  static const sunrise = Color(0xFFFF7A4D);
  static const sand = Color(0xFFF4EFE7);
  static const slate = Color(0xFF9DB4BF);
  static const line = Color(0xFF1C5568);
}

ThemeData hookCastTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: HC.deepOcean,
    cardColor: HC.panel,
    colorScheme: const ColorScheme.dark(
      primary: HC.sunrise,
      secondary: HC.teal,
      surface: HC.panel,
      onSurface: HC.sand,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: HC.deepOcean,
      elevation: 0,
      centerTitle: false,
    ),
  );
}
