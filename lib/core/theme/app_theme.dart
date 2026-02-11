import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // ── Light Color Scheme ───────────────────────────────────────────────
  static final _lightScheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF7C8B9A),
    brightness: Brightness.light,
  ).copyWith(
    surface: const Color(0xFFF5F0EB),
    onSurface: const Color(0xFF3A3A3A),
    onSurfaceVariant: const Color(0xFF8A8580),
    primary: const Color(0xFF7C8B9A),
    onPrimary: const Color(0xFFFFFFFF),
    primaryContainer: const Color(0xFF6B7A89),
    onPrimaryContainer: const Color(0xFFFFFFFF),
    error: const Color(0xFFC4897A),
    onError: const Color(0xFFFFFFFF),
    errorContainer: const Color(0xFFD4A99A),
    surfaceDim: const Color(0xFFE5DFD8),
    surfaceContainerHighest: const Color(0xFFEDE8E2),
  );

  // ── Dark Color Scheme ────────────────────────────────────────────────
  static final _darkScheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF7C8B9A),
    brightness: Brightness.dark,
  ).copyWith(
    surface: const Color(0xFF2A2825),
    onSurface: const Color(0xFFE8E4E0),
    onSurfaceVariant: const Color(0xFF9A9590),
    primary: const Color(0xFF9AACBE),
    onPrimary: const Color(0xFF1E1D1B),
    primaryContainer: const Color(0xFF6B7A89),
    onPrimaryContainer: const Color(0xFFE8E4E0),
    error: const Color(0xFFC4897A),
    onError: const Color(0xFF1E1D1B),
    errorContainer: const Color(0xFFD4A99A),
    surfaceDim: const Color(0xFF1E1D1B),
    surfaceContainerHighest: const Color(0xFF353230),
  );

  // ── Typography ───────────────────────────────────────────────────────
  // Matches the design spec typography table.
  // System font (Roboto / SF Pro) is used by default.
  static const _textTheme = TextTheme(
    displayLarge: TextStyle(fontSize: 36, fontWeight: FontWeight.w700),
    headlineLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
    headlineMedium: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
    titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
    labelMedium: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      letterSpacing: 1.5,
    ),
    labelSmall: TextStyle(fontSize: 10, fontWeight: FontWeight.w400),
    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
  );

  // ── Theme Data ───────────────────────────────────────────────────────
  static ThemeData get light => ThemeData(
        colorScheme: _lightScheme,
        textTheme: _textTheme,
        useMaterial3: true,
      );

  static ThemeData get dark => ThemeData(
        colorScheme: _darkScheme,
        textTheme: _textTheme,
        useMaterial3: true,
      );
}
