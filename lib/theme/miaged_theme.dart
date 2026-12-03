import 'package:flutter/material.dart';

ThemeData miagedTheme() {
  const ink = Color(0xFF231E37);
  const paper = Color(0xFFF7F5FA);
  const violet = Color(0xFF5736AE);
  final colors = ColorScheme.fromSeed(seedColor: violet).copyWith(
    primary: violet,
    surface: paper,
    onSurface: ink,
    outline: const Color(0xFF777084),
  );
  final base = ThemeData(colorScheme: colors, useMaterial3: true);
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: colors.outline),
  );

  return base.copyWith(
    scaffoldBackgroundColor: paper,
    textTheme: base.textTheme.copyWith(
      displaySmall: base.textTheme.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -1,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: ink,
      foregroundColor: Colors.white,
      centerTitle: false,
      titleSpacing: 24,
      titleTextStyle: TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.7,
        color: Colors.white,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 17, horizontal: 16),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: violet, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
  );
}
