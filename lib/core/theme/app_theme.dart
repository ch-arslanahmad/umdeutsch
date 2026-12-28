import 'package:flutter/material.dart';

// basic class defining the app theme, including colors, fonts, and button styles

abstract final class AppTheme {
  static const actionHover = Color(0xFF0A5E43);
  static const actionSecondaryHover = Color(0xFFF0F6EF);
  static const actionSecondaryPressed = Color(0xFFE3EDE4);
  static const actionOverlay = Color(0xFF3E8A71);
  static const actionPressed = Color(0xFF084D39);
  static const actionDisabled = Color(0xFFE1E7DF);
  static const textSecondary = Color(0xFF35544D);
  static const textPrimary = Color(0xFF142D37);
  static const borderSubtle = Color(0xFFD2DDD5);
  static const surfaceBase = Color(0xFFFFFCF3);
  static const surfaceRaised = Color(0xFFFFF4CC);
  static const progressTrack = Color(0xFFDCE6DC);
  static const progressGradientStart = Color(0xFF0BA86A);
  static const feedbackErrorEdge = Color(0xFF890900);
  static const feedbackWarning = Color(0xFFFF8000);
  static const accentReward = Color(0xFFFFD45A);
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
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: _AppPageTransitionsBuilder()},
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

class _AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const _AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.of(context).disableAnimations) return child;

    final incoming = animation.drive(
      Tween<Offset>(
        begin: const Offset(0.06, 0),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
    );
    final outgoing = secondaryAnimation.drive(
      Tween<Offset>(
        begin: Offset.zero,
        end: const Offset(-0.06, 0),
      ).chain(CurveTween(curve: Curves.easeInCubic)),
    );

    return SlideTransition(
      position: outgoing,
      child: SlideTransition(position: incoming, child: child),
    );
  }
}
