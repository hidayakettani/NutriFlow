import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../recipes/domain/entities/recipe.dart';
import '../../domain/entities/meal_entry.dart';

/// Light sage daily nutrition summary banner reproducing the approved mockup.
class DailyNutritionBanner extends StatelessWidget {
  const DailyNutritionBanner({
    super.key,
    required this.totals,
    required this.targets,
    required this.onEditTargets,
  });

  final NutritionInfo totals;
  final NutritionTargets targets;
  final VoidCallback onEditTargets;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 780;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 24 : 16,
            vertical: isWide ? 18 : 16,
          ),
          decoration: BoxDecoration(
            color: colors.sageSoft,
            borderRadius: AppRadii.bannerRadius,
            border: Border.all(color: colors.sage.withValues(alpha: 0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isWide)
                Row(
                  children: [
                    Icon(Icons.rice_bowl_outlined, size: 28, color: colors.forest),
                    const SizedBox(width: 12),
                    Text(
                      AppStrings.dayTotal,
                      style: context.textTheme.titleMedium?.copyWith(
                        color: colors.forest,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    _VerticalBannerDivider(color: colors.divider),
                    Text(
                      '${NumberFormatter.formatThousands(totals.calories)} ${AppStrings.kcalUnit}',
                      style: context.textTheme.headlineLarge?.copyWith(
                        color: colors.forest,
                        fontSize: 28,
                      ),
                    ),
                    _VerticalBannerDivider(color: colors.divider),
                    Flexible(
                      child: Text(
                        '${totals.proteinGrams} g ${AppStrings.proteinShort}',
                        style: context.textTheme.headlineMedium?.copyWith(
                          color: colors.forest,
                          fontSize: 24,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: onEditTargets,
                      icon: Icon(Icons.edit_outlined, size: 17, color: colors.forest),
                      label: Text(
                        AppStrings.editTarget,
                        style: context.textTheme.labelLarge?.copyWith(
                          color: colors.forest,
                        ),
                      ),
                    ),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.rice_bowl_outlined, size: 22, color: colors.forest),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            AppStrings.dayTotal,
                            style: context.textTheme.titleSmall?.copyWith(
                              color: colors.forest,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          onPressed: onEditTargets,
                          icon: Icon(Icons.edit_outlined, size: 15, color: colors.forest),
                          label: Text(
                            AppStrings.editTarget,
                            style: context.textTheme.labelMedium?.copyWith(
                              color: colors.forest,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${NumberFormatter.formatThousands(totals.calories)} ${AppStrings.kcalUnit}',
                          style: context.textTheme.headlineLarge?.copyWith(
                            color: colors.forest,
                            fontSize: 26,
                          ),
                        ),
                        Text(
                          '${totals.proteinGrams} g ${AppStrings.proteinShort}',
                          style: context.textTheme.titleMedium?.copyWith(
                            color: colors.forest,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              const SizedBox(height: 14),
              // Elegant macro progress indicators
              Wrap(
                spacing: 20,
                runSpacing: 10,
                children: [
                  _MacroProgressItem(
                    label: AppStrings.kcalUnit,
                    current: totals.calories,
                    target: targets.calories,
                    color: colors.forest,
                    unit: '',
                  ),
                  _MacroProgressItem(
                    label: AppStrings.proteinLabel,
                    current: totals.proteinGrams,
                    target: targets.proteinGrams,
                    color: colors.forest,
                    unit: 'g',
                  ),
                  _MacroProgressItem(
                    label: AppStrings.carbsLabel,
                    current: totals.carbsGrams,
                    target: targets.carbsGrams,
                    color: colors.terracotta,
                    unit: 'g',
                  ),
                  _MacroProgressItem(
                    label: AppStrings.fatLabel,
                    current: totals.fatGrams,
                    target: targets.fatGrams,
                    color: colors.sage,
                    unit: 'g',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${AppStrings.demoBadge} · Referencias editables, no prescriben objetivos médicos.',
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _VerticalBannerDivider extends StatelessWidget {
  const _VerticalBannerDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      width: 1,
      height: 30,
      color: color,
    );
  }
}

class _MacroProgressItem extends StatelessWidget {
  const _MacroProgressItem({
    required this.label,
    required this.current,
    required this.target,
    required this.color,
    required this.unit,
  });

  final String label;
  final int current;
  final int target;
  final Color color;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;
    final ratio = target <= 0 ? 0.0 : (current / target).clamp(0.0, 1.0);
    final currentText = NumberFormatter.formatThousands(current);
    final targetText = NumberFormatter.formatThousands(target);

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 165, maxWidth: 230),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$currentText/$targetText$unit',
                style: context.textTheme.labelSmall?.copyWith(
                  color: colors.textSecondary,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: AppRadii.pillRadius,
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              backgroundColor: colors.surface.withValues(alpha: 0.72),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}

/// Interactive dialog allowing the user to edit personal demo nutrition targets.
Future<void> showEditTargetsDialog(
  BuildContext context, {
  required NutritionTargets current,
  required ValueChanged<NutritionTargets> onSave,
}) {
  final kcalCtrl = TextEditingController(text: '${current.calories}');
  final proteinCtrl = TextEditingController(text: '${current.proteinGrams}');
  final carbsCtrl = TextEditingController(text: '${current.carbsGrams}');
  final fatCtrl = TextEditingController(text: '${current.fatGrams}');

  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(
          AppStrings.editTargetsTitle,
          style: dialogContext.textTheme.headlineSmall,
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.editTargetsSubtitle,
                style: dialogContext.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: kcalCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Calorías diarias (kcal)',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: proteinCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Proteína diaria (g)',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: carbsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Carbohidratos diarios (g)',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: fatCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Grasas diarias (g)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () {
              final kcal = (int.tryParse(kcalCtrl.text) ?? current.calories)
                  .clamp(AppConstants.minCalorieTarget, AppConstants.maxCalorieTarget);
              final prot = (int.tryParse(proteinCtrl.text) ?? current.proteinGrams)
                  .clamp(20, 400);
              final carbs = (int.tryParse(carbsCtrl.text) ?? current.carbsGrams)
                  .clamp(20, 700);
              final fat = (int.tryParse(fatCtrl.text) ?? current.fatGrams)
                  .clamp(15, 250);
              onSave(
                NutritionTargets(
                  calories: kcal,
                  proteinGrams: prot,
                  carbsGrams: carbs,
                  fatGrams: fat,
                ),
              );
              Navigator.of(dialogContext).pop();
            },
            child: const Text(AppStrings.saveVerb),
          ),
        ],
      );
    },
  ).whenComplete(() {
    kcalCtrl.dispose();
    proteinCtrl.dispose();
    carbsCtrl.dispose();
    fatCtrl.dispose();
  });
}
