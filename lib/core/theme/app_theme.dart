import 'package:flutter/material.dart';

// basic class defining the app theme, including colors, fonts, and button styles

abstract final class AppTheme {
  static const actionHover = Color(0xFF0A5E43);
  static const actionSecondaryHover = Color(0xFFF0F6EF);
  static const actionSecondaryPressed = Color(0xFFE3EDE4);
  static const actionOverlay = Color(0xFF3E8A71);
  static const actionPressed = Color(0xFF084D39);
  static const feedbackErrorEdge = Color(0xFF890900);
  static const feedbackWarning = Color(0xFFFF8000);
  static const feedbackWarningEdge = Color(0xFFA6500A);
  static const _background = Color(0xFFFFFCF3);
  static const _primary = Color(0xFF0E6D4D);
  static const _onPrimary = Color(0xFFFFFFFF);
  static const _disabled = Color(0xFFE1E7DF);
  static const _onDisabled = Color(0xFF667B71);
  static const _textPrimary = Color(0xFF142D37);

  static ThemeData get light {
    return ThemeData(
      colorScheme: const ColorScheme.light(
        primary: _primary,
        onPrimary: _onPrimary,
        error: Color(0xFFB8382F),
        outline: Color(0xFF657D73),
        surface: _background,
        onSurface: _textPrimary,
      ),
      scaffoldBackgroundColor: _background,
      fontFamily: 'Atkinson Hyperlegible Next',
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 32,
          fontWeight: FontWeight.w800,
          height: 1.25,
          color: _textPrimary,
        ),
        headlineLarge: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 28,
          fontWeight: FontWeight.w800,
          height: 36 / 28,
          color: _textPrimary,
        ),
        bodyMedium: TextStyle(fontSize: 16, height: 1.5, color: _textPrimary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return _disabled;
            return _primary;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return _onDisabled;
            return _onPrimary;
          }),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontFamily: 'Atkinson Hyperlegible Next',
              fontSize: 16,
              fontWeight: FontWeight.w500,
              height: 22 / 16,
            ),
          ),
          minimumSize: const WidgetStatePropertyAll(Size.fromHeight(48)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }
}
