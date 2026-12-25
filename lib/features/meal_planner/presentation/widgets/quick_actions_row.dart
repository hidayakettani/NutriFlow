import '../../../../core/utils/date_formatter.dart';

import 'package:material_ui/material_ui.dart';

import '../../../../app/app_state.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Visually balanced quick action strip matching the approved dashboard footer.
class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({
    super.key,
    required this.state,
    required this.onAddRecipePreview,
  });

  final NutriFlowState state;
  final VoidCallback onAddRecipePreview;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 760;

        final secondary = [
          OutlinedButton.icon(
            onPressed: onAddRecipePreview,
            icon: Icon(
              Icons.add_circle_outline_rounded,
              size: 18,
              color: colors.forest,
            ),
            label: const Text(AppStrings.actionAddRecipe),
          ),
          OutlinedButton.icon(
            onPressed: () => previewWeek(context, state),
            icon: Icon(
              Icons.auto_awesome_outlined,
              size: 18,
              color: colors.forest,
            ),
            label: const Text(AppStrings.actionBuildWeek),
          ),
          OutlinedButton.icon(
            onPressed: () => state.navigateTo(AppDestination.batchCooking),
            icon: Icon(Icons.kitchen_outlined, size: 18, color: colors.forest),
            label: const Text(AppStrings.actionBatchCook),
          ),
        ];

        final primary = FilledButton.icon(
          onPressed: () => state.navigateTo(AppDestination.shopping),
          icon: const Icon(Icons.shopping_cart_outlined, size: 19),
          label: const Text(AppStrings.actionCreateShoppingList),
        );

        if (isWide) {
          return Row(
            children: [
              Expanded(child: secondary[2]),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: secondary[0]),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: secondary[1]),
              const SizedBox(width: AppSpacing.md),
              Expanded(flex: 2, child: primary),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            primary,
            const SizedBox(height: AppSpacing.xs),
            Wrap(spacing: 8, runSpacing: 8, children: secondary),
          ],
        );
      },
    );
  }
}

Future<void> previewWeek(BuildContext context, NutriFlowState state) async {
  final plan = state.suggestWeek();
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(DateFormatter.formatWeekRange(plan.keys.first)),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Una porción por comida · Referencia diaria de ${state.targets.calories} kcal y ${state.targets.proteinGrams} g de proteína. Valores estimados.',
              ),
              const SizedBox(height: 8),
              const Text(
                'Al aplicar se reemplazan las comidas de esta semana. Tus recetas se conservan.',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              for (final day in plan.entries) ...[
                const Divider(),
                Text(
                  DateFormatter.formatFullDate(day.key),
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
                for (final r in day.value)
                  Text('${r.category.label} · ${r.title}'),
                Text(
                  '${state.totalFor(day.value).calories} kcal · ${state.totalFor(day.value).proteinGrams} g de proteína',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Aplicar semana'),
        ),
      ],
    ),
  );
  if (ok == true && context.mounted) state.applyWeek(plan);
}
