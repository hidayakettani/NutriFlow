import 'package:material_ui/material_ui.dart';

/// Semantic color tokens derived from the approved NutriFlow visual identity.
abstract final class AppColors {
  // Light palette (approved cookbook reference)
  static const Color lightBackground = Color(0xFFFAF8F3);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceMuted = Color(0xFFF3EFE6);
  static const Color forestGreen = Color(0xFF193D28);
  static const Color forestGreenHover = Color(0xFF235237);
  static const Color sageGreen = Color(0xFF9BAE89);
  static const Color lightSage = Color(0xFFE5EBD9);
  static const Color terracotta = Color(0xFFC56B48);
  static const Color terracottaDark = Color(0xFFA95534);
  static const Color peach = Color(0xFFFAE4D7);
  static const Color lightTextPrimary = Color(0xFF202820);
  static const Color lightTextSecondary = Color(0xFF697267);
  static const Color lightBorder = Color(0xFFE3DDD1);
  static const Color lightDivider = Color(0xFFD2CBBF);

  // Dark palette (warm editorial forest tone)
  static const Color darkBackground = Color(0xFF141B16);
  static const Color darkSurface = Color(0xFF1D2620);
  static const Color darkSurfaceMuted = Color(0xFF26322A);
  static const Color darkPrimary = Color(0xFF9BAE89);
  static const Color darkPrimaryContainer = Color(0xFF284231);
  static const Color darkSageSurface = Color(0xFF243429);
  static const Color darkTerracotta = Color(0xFFDC8866);
  static const Color darkPeachContainer = Color(0xFF422C22);
  static const Color darkTextPrimary = Color(0xFFF1EFE9);
  static const Color darkTextSecondary = Color(0xFFAAB5A8);
  static const Color darkBorder = Color(0xFF334036);
  static const Color darkDivider = Color(0xFF3B493E);

  // Semantic accents
  static const Color proteinAccent = Color(0xFF193D28);
  static const Color carbsAccent = Color(0xFFC56B48);
  static const Color fatAccent = Color(0xFF8C9F79);
}

/// ThemeExtension exposing NutriFlow custom tokens for light and dark modes.
@immutable
class NutriFlowColors extends ThemeExtension<NutriFlowColors> {
  const NutriFlowColors({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.forest,
    required this.sage,
    required this.sageSoft,
    required this.terracotta,
    required this.peach,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.divider,
    required this.onForest,
    required this.onPeach,
  });

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color forest;
  final Color sage;
  final Color sageSoft;
  final Color terracotta;
  final Color peach;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color divider;
  final Color onForest;
  final Color onPeach;

  static const NutriFlowColors light = NutriFlowColors(
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    surfaceMuted: AppColors.lightSurfaceMuted,
    forest: AppColors.forestGreen,
    sage: AppColors.sageGreen,
    sageSoft: AppColors.lightSage,
    terracotta: AppColors.terracotta,
    peach: AppColors.peach,
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    border: AppColors.lightBorder,
    divider: AppColors.lightDivider,
    onForest: Color(0xFFFFFFFF),
    onPeach: Color(0xFF7D3F27),
  );

  static const NutriFlowColors dark = NutriFlowColors(
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    surfaceMuted: AppColors.darkSurfaceMuted,
    forest: AppColors.darkPrimary,
    sage: AppColors.sageGreen,
    sageSoft: AppColors.darkSageSurface,
    terracotta: AppColors.darkTerracotta,
    peach: AppColors.darkPeachContainer,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    border: AppColors.darkBorder,
    divider: AppColors.darkDivider,
    onForest: Color(0xFF141B16),
    onPeach: Color(0xFFF6C6AF),
  );

  @override
  NutriFlowColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? forest,
    Color? sage,
    Color? sageSoft,
    Color? terracotta,
    Color? peach,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? divider,
    Color? onForest,
    Color? onPeach,
  }) {
    return NutriFlowColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      forest: forest ?? this.forest,
      sage: sage ?? this.sage,
      sageSoft: sageSoft ?? this.sageSoft,
      terracotta: terracotta ?? this.terracotta,
      peach: peach ?? this.peach,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      onForest: onForest ?? this.onForest,
      onPeach: onPeach ?? this.onPeach,
    );
  }

  @override
  NutriFlowColors lerp(ThemeExtension<NutriFlowColors>? other, double t) {
    if (other is! NutriFlowColors) return this;
    return NutriFlowColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      forest: Color.lerp(forest, other.forest, t)!,
      sage: Color.lerp(sage, other.sage, t)!,
      sageSoft: Color.lerp(sageSoft, other.sageSoft, t)!,
      terracotta: Color.lerp(terracotta, other.terracotta, t)!,
      peach: Color.lerp(peach, other.peach, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      onForest: Color.lerp(onForest, other.onForest, t)!,
      onPeach: Color.lerp(onPeach, other.onPeach, t)!,
    );
  }
}

/// Convenience extension for accessing [NutriFlowColors] via [BuildContext].
extension NutriFlowThemeX on BuildContext {
  NutriFlowColors get nfColors =>
      Theme.of(this).extension<NutriFlowColors>() ?? NutriFlowColors.light;

  TextTheme get textTheme => Theme.of(this).textTheme;
}
