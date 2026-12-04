import 'package:flutter/material.dart';

abstract final class MiagedPalette {
  static const ink = Color(0xFF211D19);
  static const paper = Color(0xFFF7F3EE);
  static const surface = Color(0xFFFCF9F5);
  static const accent = Color(0xFF342B24);
  static const sand = Color(0xFFE7DED3);
  static const line = Color(0xFFDDD4CA);
  static const muted = Color(0xFF645952);
  static const success = Color(0xFF374C30);
  static const successSurface = Color(0xFFE1EAD6);
}

ThemeData miagedTheme() {
  final colors = ColorScheme.fromSeed(seedColor: MiagedPalette.accent).copyWith(
    primary: MiagedPalette.accent,
    onPrimary: MiagedPalette.surface,
    primaryContainer: MiagedPalette.sand,
    onPrimaryContainer: MiagedPalette.ink,
    surface: MiagedPalette.paper,
    surfaceContainerLowest: MiagedPalette.surface,
    surfaceContainerHigh: MiagedPalette.sand,
    onSurface: MiagedPalette.ink,
    onSurfaceVariant: MiagedPalette.muted,
    outline: const Color(0xFF8D8075),
    outlineVariant: MiagedPalette.line,
  );
  final base = ThemeData(
    colorScheme: colors,
    fontFamily: 'DM Sans',
    useMaterial3: true,
  );
  const border = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(11)),
    borderSide: BorderSide(color: MiagedPalette.line),
  );
  const buttons = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  );
  final text = base.textTheme;

  return base.copyWith(
    scaffoldBackgroundColor: MiagedPalette.paper,
    textTheme: text.copyWith(
      displayLarge: text.displayLarge?.copyWith(
        fontFamily: 'Gloock',
        height: 1.04,
      ),
      displayMedium: text.displayMedium?.copyWith(
        fontFamily: 'Gloock',
        height: 1.04,
      ),
      displaySmall: text.displaySmall?.copyWith(
        fontFamily: 'Gloock',
        height: 1.04,
      ),
      headlineMedium: text.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -.65,
      ),
      headlineSmall: text.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -.45,
      ),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: MiagedPalette.paper,
      foregroundColor: MiagedPalette.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      toolbarHeight: 58,
      titleSpacing: 18,
      titleTextStyle: TextStyle(
        fontFamily: 'DM Sans',
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: MiagedPalette.ink,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: MiagedPalette.surface,
      elevation: 0,
      selectedItemColor: MiagedPalette.accent,
      unselectedItemColor: MiagedPalette.muted,
      selectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      unselectedLabelStyle: TextStyle(fontSize: 12),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: MiagedPalette.surface,
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: MiagedPalette.accent, width: 2),
      ),
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: MiagedPalette.accent,
      selectionColor: MiagedPalette.sand,
      selectionHandleColor: MiagedPalette.accent,
    ),
    dividerTheme: const DividerThemeData(color: MiagedPalette.line),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 50),
        shape: buttons,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: buttons,
        side: const BorderSide(color: MiagedPalette.line),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: buttons,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: MiagedPalette.accent,
      shape: buttons,
    ),
    dialogTheme: const DialogThemeData(backgroundColor: MiagedPalette.surface),
  );
}
