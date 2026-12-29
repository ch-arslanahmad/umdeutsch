import 'package:flutter/material.dart';

// basic class defining the app theme, including colors, fonts, and button styles

abstract final class AppTheme {
  static const actionHover = Color(0xFF0A5E43);
  static const actionLink = Color(0xFF124C42);
  static const actionSecondaryHover = Color(0xFFF0F6EF);
  static const actionSecondaryPressed = Color(0xFFE3EDE4);
  static const actionOverlay = Color(0xFF3E8A71);
  static const actionPressed = Color(0xFF084D39);
  static const actionDisabled = Color(0xFFE1E7DF);
  static const textSecondary = Color(0xFF35544D);
  static const textMuted = Color(0xFF526A62);
  static const textPrimary = Color(0xFF142D37);
  static const borderSubtle = Color(0xFFD2DDD5);
  static const surfaceBase = Color(0xFFFFFCF3);
  static const surfaceSunken = Color(0xFFF1F3ED);
  static const surfaceRaised = Color(0xFFFFF4CC);
  static const progressTrack = Color(0xFFDCE6DC);
  static const progressGradientStart = Color(0xFF0BA86A);
  static const feedbackErrorEdge = Color(0xFF890900);
  static const feedbackWarning = Color(0xFFFF8000);
  static const accentReward = Color(0xFFFFD45A);
  static const brandSunshine = Color(0xFFFFE27B);
  static const feedbackSuccess = Color(0xFF187443);
  static const feedbackError = Color(0xFFB8382F);
  static const feedbackWarningEdge = Color(0xFFA6500A);
  static const _background = surfaceBase;
  static const _primary = Color(0xFF0E6D4D);
  static const _onPrimary = Color(0xFFFFFFFF);
  static const _disabled = actionDisabled;
  static const _onDisabled = Color(0xFF667B71);
  static const _textPrimary = textPrimary;

  // The twelve typography roles in DESIGN.md.
  static const headingFont = 'Manrope';
  static const bodyFont = 'Atkinson Hyperlegible Next';
  static const displayStyle = TextStyle(
    fontFamily: headingFont,
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 40 / 32,
  );
  static const pageHeadingStyle = TextStyle(
    fontFamily: headingFont,
    fontSize: 28,
    fontWeight: FontWeight.w800,
    height: 36 / 28,
  );
  static const sectionHeadingStyle = TextStyle(
    fontFamily: headingFont,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 28 / 22,
  );
  static const cardHeadingStyle = TextStyle(
    fontFamily: headingFont,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 24 / 18,
  );
  static const feedbackHeadingStyle = TextStyle(
    fontFamily: headingFont,
    fontSize: 20,
    fontWeight: FontWeight.w800,
    height: 24 / 20,
  );
  static const lessonWordStyle = TextStyle(
    fontFamily: bodyFont,
    fontSize: 24,
    fontWeight: FontWeight.w500,
    height: 32 / 24,
  );
  static const lessonPromptStyle = TextStyle(
    fontFamily: bodyFont,
    fontSize: 20,
    fontWeight: FontWeight.w500,
    height: 28 / 20,
  );
  static const bodyStyle = TextStyle(
    fontFamily: bodyFont,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
  );
  static const buttonStyle = TextStyle(
    fontFamily: bodyFont,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 22 / 16,
  );
  static const labelStyle = TextStyle(
    fontFamily: bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 20 / 14,
  );
  static const helperStyle = TextStyle(
    fontFamily: bodyFont,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
  );
  static const metadataStyle = TextStyle(
    fontFamily: bodyFont,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 18 / 12,
  );

  static ThemeData get light {
    return ThemeData(
      colorScheme: const ColorScheme.light(
        primary: _primary,
        onPrimary: _onPrimary,
        error: feedbackError,
        outline: Color(0xFF657D73),
        surface: _background,
        onSurface: _textPrimary,
      ),
      scaffoldBackgroundColor: _background,
      fontFamily: bodyFont,
      textTheme: TextTheme(
        displayLarge: displayStyle.copyWith(color: textPrimary),
        headlineLarge: pageHeadingStyle.copyWith(color: textPrimary),
        bodyMedium: bodyStyle.copyWith(color: textPrimary),
        labelLarge: labelStyle.copyWith(color: textPrimary),
        bodySmall: helperStyle.copyWith(color: textPrimary),
        labelSmall: metadataStyle.copyWith(color: textPrimary),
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
