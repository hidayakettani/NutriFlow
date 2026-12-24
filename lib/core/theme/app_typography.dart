import 'package:material_ui/material_ui.dart';

/// Typography definitions pairing Playfair Display (editorial serif headings)
/// with Inter (readable sans-serif body text), bundled locally via OFL 1.1.
abstract final class AppTypography {
  static const String displayFontFamily = 'PlayfairDisplay';
  static const String bodyFontFamily = 'Inter';

  static TextStyle _display(
    double size, {
    required Color color,
    double weight = 700,
    double height = 1.16,
    double letterSpacing = -0.4,
  }) {
    return TextStyle(
      fontFamily: displayFontFamily,
      fontSize: size,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontWeight: _closestWeight(weight),
      fontVariations: [FontVariation('wght', weight)],
    );
  }

  static TextStyle _body(
    double size, {
    required Color color,
    double weight = 400,
    double height = 1.42,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: bodyFontFamily,
      fontSize: size,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontWeight: _closestWeight(weight),
      fontVariations: [FontVariation('wght', weight)],
    );
  }

  static FontWeight _closestWeight(double w) {
    if (w >= 700) return FontWeight.w700;
    if (w >= 600) return FontWeight.w600;
    if (w >= 500) return FontWeight.w500;
    return FontWeight.w400;
  }

  /// Builds the full accessible [TextTheme] for the provided text colors.
  static TextTheme buildTextTheme({
    required Color primary,
    required Color secondary,
  }) {
    return TextTheme(
      displaySmall: _display(38, color: primary, weight: 700, height: 1.1),
      headlineLarge: _display(30, color: primary, weight: 700, height: 1.14),
      headlineMedium: _display(24, color: primary, weight: 700, height: 1.18),
      headlineSmall: _display(20, color: primary, weight: 700, height: 1.22),
      titleLarge: _display(19, color: primary, weight: 700, height: 1.24, letterSpacing: -0.2),
      titleMedium: _body(15.5, color: primary, weight: 600, height: 1.32),
      titleSmall: _body(13.5, color: primary, weight: 600, height: 1.3),
      bodyLarge: _body(15, color: primary, weight: 400, height: 1.48),
      bodyMedium: _body(13.5, color: secondary, weight: 400, height: 1.44),
      bodySmall: _body(12, color: secondary, weight: 400, height: 1.36),
      labelLarge: _body(14, color: primary, weight: 600, height: 1.2),
      labelMedium: _body(12.5, color: primary, weight: 600, height: 1.2),
      labelSmall: _body(11, color: secondary, weight: 500, height: 1.2),
    );
  }
}
