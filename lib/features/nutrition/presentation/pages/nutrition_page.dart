import 'package:material_ui/material_ui.dart';

import '../../../../app/app_state.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../shared/widgets/protein_tools.dart';
import '../../../recipes/presentation/pages/recipe_detail_page.dart';
import '../../../meal_planner/presentation/widgets/daily_nutrition_banner.dart';

class NutritionPage extends StatelessWidget {
  const NutritionPage({super.key, required this.state});

  final NutriFlowState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;
    final days = state.currentWeekDays;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppConstants.desktopMaxWidth,
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
          children: [
            Text(
              AppStrings.nutritionTitle,
              style: context.textTheme.headlineLarge,
            ),
            Text(DateFormatter.formatFullDate(state.selectedDate)),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.flag_outlined),
                    title: const Text('Mi objetivo'),
                    subtitle: Text(state.goal?.label ?? 'Elegí tu objetivo'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => showModalBottomSheet<void>(
                      context: context,
                      builder: (ctx) => SafeArea(
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const ListTile(
                                title: Text('Mi objetivo'),
                                subtitle: Text(
                                  'Tus metas de energía y proteína se editan por separado.',
                                ),
                              ),
                              for (final goal in [...PersonalGoal.values, null])
                                ListTile(
                                  title: Text(goal?.label ?? 'Sin objetivo'),
                                  trailing: state.goal == goal
                                      ? const Icon(Icons.check)
                                      : null,
                                  onTap: () {
                                    state.setGoal(goal);
                                    Navigator.pop(ctx);
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: state.powder?.photo == null
                        ? const Icon(Icons.local_drink_outlined)
                        : Image.memory(
                            state.powder!.photo!,
                            width: 42,
                            height: 42,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const Icon(Icons.local_drink_outlined),
                          ),
                    title: const Text('Mi proteína'),
                    subtitle: Text(
                      state.powder == null
                          ? 'Agregar producto y foto'
                          : '${state.powder!.brand} · ${state.powder!.perScoop[1]} g de proteína por scoop',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => configurePowder(context, state),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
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

            Text(
              state.isSelectedDateToday
                  ? '¿Qué me falta hoy?'
                  : '¿Qué me falta ese día?',
              style: context.textTheme.headlineSmall,
            ),
            Text(
              state.proteinGap == 0
                  ? 'Tu menú alcanza el objetivo de proteína.'
                  : 'Según tu menú, faltan ${state.proteinGap} g de proteína. Opciones por porción para elegir, no para sumar todas.',
            ),
            const SizedBox(height: 8),
            for (final r in state.suggestions)
              Card(
                child: ListTile(
                  title: Text(r.title),
                  subtitle: Text(
                    '${r.nutritionPerServing.proteinGrams} g de proteína · ${r.nutritionPerServing.calories} kcal\n${state.pantryMatches(r)} de ${r.ingredients.length} ingredientes en casa',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      showRecipeDetail(context, state: state, recipe: r),
                ),
              ),
            const SizedBox(height: 20),
            Text(
              AppStrings.weeklyOverviewTitle,
              style: context.textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.sm),

            for (final day in days)
              Builder(
                builder: (context) {
                  final info = state.nutritionForDate(day);
                  final ratio = state.targets.calories <= 0
                      ? 0.0
                      : (info.calories / state.targets.calories).clamp(
                          0.0,
                          1.0,
                        );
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
                        Wrap(
                          spacing: 12,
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
                            valueColor: AlwaysStoppedAnimation<Color>(
                              colors.forest,
                            ),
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
