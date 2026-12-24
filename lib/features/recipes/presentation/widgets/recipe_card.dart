import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../shared/widgets/nutrition_badge.dart';
import '../../../../shared/widgets/recipe_image.dart';
import '../../domain/entities/recipe.dart';

/// Editorial recipe card matching the approved NutriFlow cookbook visual identity.
class RecipeCard extends StatelessWidget {
  const RecipeCard({
    super.key,
    required this.recipe,
    required this.onTap,
    required this.onToggleFavorite,
    this.servings,
    this.onServingsChanged,
    this.showCuisineBadge = false,
  });

  final Recipe recipe;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  /// When provided, displays inline serving quantity controls and scales macros.
  final int? servings;
  final ValueChanged<int>? onServingsChanged;
  final bool showCuisineBadge;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;
    final brightness = Theme.of(context).brightness;
    final effectiveServings = servings ?? 1;
    final scaled = recipe.nutritionPerServing.scale(effectiveServings);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: colors.border.withValues(alpha: 0.72)),
        boxShadow: AppShadows.forBrightness(brightness),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadii.cardRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Food photograph with top-right favorite heart overlay
              AspectRatio(
                aspectRatio: 4 / 3,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    RecipeImage(
                      assetPath: recipe.imageAsset,
                      photo: recipe.photo,
                      semanticLabel: recipe.title,
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: _FavoriteOverlayButton(
                        isFavorite: recipe.isFavorite,
                        onPressed: onToggleFavorite,
                      ),
                    ),
                    if (showCuisineBadge)
                      Positioned(
                        left: 10,
                        bottom: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surface.withValues(alpha: 0.92),
                            borderRadius: AppRadii.pillRadius,
                          ),
                          child: Text(
                            recipe.cuisine.label,
                            style: context.textTheme.labelSmall?.copyWith(
                              color: colors.forest,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: NutritionBadge(
                            label: recipe.category.label,
                            icon: recipe.category.icon,
                            compact: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.schedule_rounded,
                          size: 13,
                          color: colors.textSecondary,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${recipe.prepMinutes} ${AppStrings.minutesShort}',
                          style: context.textTheme.bodySmall?.copyWith(
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      recipe.title,
                      style: context.textTheme.titleLarge?.copyWith(
                        fontSize: 18.5,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${NumberFormatter.formatThousands(scaled.calories)} ${AppStrings.kcalUnit} · '
                      '${scaled.proteinGrams} g ${AppStrings.proteinShort}',
                      style: context.textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        color: colors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (servings != null && onServingsChanged != null) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            effectiveServings == 1
                                ? '1 ${AppStrings.servingSingular}'
                                : '$effectiveServings ${AppStrings.servingPlural}',
                            style: context.textTheme.labelSmall?.copyWith(
                              color: colors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Spacer(),
                          _ServingStepper(
                            value: effectiveServings,
                            onChanged: onServingsChanged!,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FavoriteOverlayButton extends StatelessWidget {
  const _FavoriteOverlayButton({
    required this.isFavorite,
    required this.onPressed,
  });

  final bool isFavorite;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;

    return Tooltip(
      message: isFavorite
          ? AppStrings.favoriteRemoveTooltip
          : AppStrings.favoriteAddTooltip,
      child: Material(
        color: colors.surface.withValues(alpha: 0.94),
        shape: const CircleBorder(),
        elevation: 2,
        shadowColor: Colors.black26,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 36,
            height: 36,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                key: ValueKey(isFavorite),
                size: 19,
                color: isFavorite ? colors.terracotta : colors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ServingStepper extends StatelessWidget {
  const _ServingStepper({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: AppRadii.pillRadius,
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperIconButton(
            tooltip: 'Quitar porción',
            icon: Icons.remove_rounded,
            enabled: value > 1,
            onPressed: value > 1 ? () => onChanged(value - 1) : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              '$value',
              style: context.textTheme.labelMedium?.copyWith(
                color: colors.forest,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          _StepperIconButton(
            tooltip: 'Sumar porción',
            icon: Icons.add_rounded,
            enabled: value < 12,
            onPressed: value < 12 ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _StepperIconButton extends StatelessWidget {
  const _StepperIconButton({
    required this.tooltip,
    required this.icon,
    required this.enabled,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final bool enabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;

    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(
        icon,
        size: 16,
        color: enabled ? colors.forest : colors.divider,
      ),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
      visualDensity: VisualDensity.compact,
    );
  }
}
