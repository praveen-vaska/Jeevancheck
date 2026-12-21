import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppTypography {
  static const List<String> _indicFallbacks = [
    'Noto Sans Telugu',
    'Noto Sans Devanagari',
    'Kohinoor Telugu',
    'Kohinoor Devanagari',
    'Roboto',
    'sans-serif',
  ];

  static TextTheme buildTextTheme({
    required Color primaryColor,
    required Color secondaryColor,
    bool useGoogleFonts = true,
  }) {
    final base = TextTheme(
      displayLarge: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.7,
        height: 1.15,
        color: primaryColor,
        fontFamilyFallback: _indicFallbacks,
      ),
      displayMedium: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.2,
        color: primaryColor,
        fontFamilyFallback: _indicFallbacks,
      ),
      headlineLarge: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.25,
        color: primaryColor,
        fontFamilyFallback: _indicFallbacks,
      ),
      headlineMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.25,
        height: 1.28,
        color: primaryColor,
        fontFamilyFallback: _indicFallbacks,
      ),
      headlineSmall: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.15,
        height: 1.32,
        color: primaryColor,
        fontFamilyFallback: _indicFallbacks,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: primaryColor,
        fontFamilyFallback: _indicFallbacks,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: primaryColor,
        fontFamilyFallback: _indicFallbacks,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: primaryColor,
        fontFamilyFallback: _indicFallbacks,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: primaryColor,
        fontFamilyFallback: _indicFallbacks,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: primaryColor,
        fontFamilyFallback: _indicFallbacks,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: secondaryColor,
        fontFamilyFallback: _indicFallbacks,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        height: 1.3,
        color: primaryColor,
        fontFamilyFallback: _indicFallbacks,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        height: 1.3,
        color: secondaryColor,
        fontFamilyFallback: _indicFallbacks,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.25,
        height: 1.25,
        color: secondaryColor,
        fontFamilyFallback: _indicFallbacks,
      ),
    );

    if (!useGoogleFonts) {
      return base;
    }

    return GoogleFonts.interTextTheme(base);
  }
}
