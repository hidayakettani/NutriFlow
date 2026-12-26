import 'package:material_ui/material_ui.dart';

import '../../../../app/app_state.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../kitchen/actions.dart';
import '../../../../kitchen/plan.dart';

class BatchCookingPage extends StatefulWidget {
  const BatchCookingPage({super.key, required this.state});
  final NutriFlowState state;
  @override
  State<BatchCookingPage> createState() => _BatchPage();
}

class _BatchPage extends State<BatchCookingPage> {
  int period = 0;
  final excluded = <String>{};
  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final days = s.currentWeekDays;
    final week = DateFormatter.toDateKey(days.first);
    final dishes = weekDishes(s, period);
    final chosen = dishes
        .where((d) => !excluded.contains(d.recipe.id))
        .toList();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text(
              'Cocinar en tandas',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Row(
              children: [
                IconButton(
                  tooltip: 'Semana anterior',
                  onPressed: s.previousWeek,
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    DateFormatter.formatWeekRange(days.first),
                    textAlign: TextAlign.center,
                  ),
                ),
                IconButton(
                  tooltip: 'Semana siguiente',
                  onPressed: s.nextWeek,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final option in [
                  'Toda la semana',
                  'Domingo',
                  'Miércoles',
                ].indexed)
                  ChoiceChip(
                    label: Text(option.$2),
                    selected: period == option.$1,
                    onSelected: (_) => setState(() => period = option.$1),
                  ),
              ],
            ),
            if (period != 0)
              Text(
                period == 1
                    ? 'Domingo anterior · menú de lunes a miércoles'
                    : 'Miércoles · menú de jueves a domingo',
              ),
            if (dishes.isEmpty)
              const Text(
                'Sumá recetas al menú de estos días. También podés elegirlas en Recetas.',
              )
            else ...[
              ExpansionTile(
                key: ValueKey('$week-$period'),
                title: Text(
                  'Elegí las recetas (${chosen.length}/${dishes.length})',
                ),
                children: [
                  TextButton(
                    onPressed: () => setState(() {
                      if (chosen.isEmpty) {
                        excluded.clear();
                      } else {
                        excluded.addAll(dishes.map((d) => d.recipe.id));
                      }
                    }),
                    child: Text(
                      chosen.isEmpty ? 'Seleccionar todas' : 'Quitar selección',
                    ),
                  ),
                  for (final d in dishes)
                    CheckboxListTile(
                      value: !excluded.contains(d.recipe.id),
                      title: Text(d.recipe.title),
                      subtitle: Text(d.label),
                      onChanged: (v) => setState(() {
                        if (v == true) {
                          excluded.remove(d.recipe.id);
                        } else {
                          excluded.add(d.recipe.id);
                        }
                      }),
                    ),
                ],
              ),
              Session(s, chosen, week),
            ],
          ],
        ),
      ),
    );
  }
}
