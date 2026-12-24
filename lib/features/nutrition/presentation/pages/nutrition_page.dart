import 'package:material_ui/material_ui.dart';

import '../../../../app/app_state.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../shared/widgets/nutrition_badge.dart';
import '../../../../shared/widgets/preview_banner.dart';
import '../../../meal_planner/presentation/widgets/daily_nutrition_banner.dart';

/// Preview screen displaying weekly calorie and protein overview derived
/// dynamically from the current demo meal plan.
class NutritionPage extends StatelessWidget {
  const NutritionPage({super.key, required this.state});

  final NutriFlowState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;
    final days = state.currentWeekDays;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppConstants.desktopMaxWidth),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  AppStrings.nutritionTitle,
                  style: context.textTheme.headlineLarge,
                ),
                NutritionBadge(
                  label: AppStrings.previewBadge,
                  icon: Icons.pie_chart_outline_rounded,
                  backgroundColor: colors.sageSoft,
                  foregroundColor: colors.forest,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(AppStrings.nutritionSubtitle, style: context.textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.md),
            const PreviewBanner(),
            const SizedBox(height: AppSpacing.lg),

            DailyNutritionBanner(
              totals: state.selectedDayNutrition,
              targets: state.targets,
              onEditTargets: () => showEditTargetsDialog(
                context,
                current: state.targets,
                onSave: state.updateTargets,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            Text(AppStrings.weeklyOverviewTitle, style: context.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),

            for (final day in days)
              Builder(
                builder: (context) {
                  final info = state.nutritionForDate(day);
                  final ratio = state.targets.calories <= 0
                      ? 0.0
                      : (info.calories / state.targets.calories).clamp(0.0, 1.0);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: AppRadii.cardRadius,
                      border: Border.all(color: colors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              DateFormatter.formatFullDate(day),
                              style: context.textTheme.titleSmall,
                            ),
                            Text(
                              '${NumberFormatter.formatThousands(info.calories)} ${AppStrings.kcalUnit} · '
                              '${info.proteinGrams} g P',
                              style: context.textTheme.labelMedium?.copyWith(
                                color: colors.forest,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: AppRadii.pillRadius,
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 7,
                            backgroundColor: colors.sageSoft,
                            valueColor: AlwaysStoppedAnimation<Color>(colors.forest),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
