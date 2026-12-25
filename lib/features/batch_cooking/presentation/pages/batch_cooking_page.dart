import 'package:material_ui/material_ui.dart';

import '../../../../app/app_state.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../recipes/domain/entities/recipe.dart';

class BatchCookingPage extends StatelessWidget {
  const BatchCookingPage({super.key, required this.state});
  final NutriFlowState state;
  @override
  Widget build(BuildContext context) {
    final portions = <Recipe, int>{};
    final dates = <Recipe, List<String>>{};
    for (final e in state.weekEntries) {
      final r = state.recipeById(e.recipeId);
      if (r == null) continue;
      portions[r] = (portions[r] ?? 0) + e.servings;
      (dates[r] ??= []).add(
        '${DateFormatter.weekdayShort(DateTime.parse(e.dateKey))} ×${e.servings}',
      );
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 740),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              AppStrings.batchCookingTitle,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(DateFormatter.formatWeekRange(state.currentWeekDays.first)),
            const SizedBox(height: 12),
            if (portions.isEmpty)
              const Text('Sumá recetas a tu semana para preparar las tandas.')
            else
              const Text(
                'Agrupamos las porciones de cada receta. Abrí una tanda para ver cantidades y pasos. Si hay cantidades en el texto original, usá las de la lista ajustada.',
              ),
            const SizedBox(height: 12),
            for (final r in portions.keys)
              Card(
                child: ExpansionTile(
                  title: Text(r.title),
                  subtitle: Text(
                    '${portions[r]} porciones · ${dates[r]!.join(" · ")}',
                  ),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  childrenPadding: const EdgeInsets.all(14),
                  children: [
                    for (final i in r.ingredients)
                      Text(
                        '• ${NumberFormatter.formatQuantity(i.quantity * portions[r]! / r.defaultServings)} ${i.unit} · ${i.name}',
                      ),
                    const Divider(),
                    for (final step in r.steps.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text('${step.$1 + 1}. ${step.$2}'),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
