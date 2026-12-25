import 'package:material_ui/material_ui.dart';

import '../../../../app/app_state.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../shared/widgets/food_picker.dart';
import "../../../../features/recipes/domain/entities/recipe.dart";

class PantryPage extends StatelessWidget {
  const PantryPage({super.key, required this.state});
  final NutriFlowState state;

  Future<void> edit(
    BuildContext context, {
    PantryStock? item,
    String name = '',
    String unit = 'g',
  }) async {
    final existing =
        item ??
        state.stock
            .where((e) => e.key == PantryStock.keyFor(name, unit))
            .firstOrNull;
    var label = existing?.name ?? name;
    var amount = existing?.quantity.toString() ?? '';
    var measure = existing?.unit ?? unit;
    String? error;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          scrollable: true,
          title: Text(
            existing == null ? 'Agregar a la despensa' : 'Editar existencias',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: label,
                maxLength: 160,
                onChanged: (v) => label = v,
                decoration: const InputDecoration(
                  labelText: 'Ingrediente',
                  counterText: '',
                ),
              ),
              TextFormField(
                initialValue: amount,
                onChanged: (v) => amount = v,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Cantidad disponible',
                ),
              ),
              DropdownButtonFormField<String>(
                initialValue: measure,
                decoration: const InputDecoration(labelText: 'Unidad'),
                items: [
                  for (final u in PantryStock.units)
                    DropdownMenuItem(value: u, child: Text(u)),
                ],
                onChanged: (v) => measure = v ?? measure,
              ),
              if (error != null)
                Text(
                  error!,
                  style: TextStyle(color: Theme.of(ctx).colorScheme.error),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                final n = double.tryParse(amount.replaceAll(',', '.')) ?? 0;
                if (label.trim().isEmpty ||
                    !n.isFinite ||
                    n <= 0 ||
                    n > 1000000) {
                  refresh(
                    () => error = 'Revisá el nombre y la cantidad (mayor que 0 y hasta 1.000.000).',
                  );
                } else if (!state.setStock(
                  PantryStock(label.trim(), n, measure),
                  previousKey: existing?.key,
                )) {
                  refresh(
                    () => error =
                        'Ya lo tenés. Editá la cantidad en la fila existente.',
                  );
                } else {
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = state.stock;
    final suggestions = <String, String>{
      for (final entry in state.weekEntries)
        for (final i
            in state.recipeById(entry.recipeId)?.ingredients ??
                const <RecipeIngredient>[])
          if (PantryStock.units.contains(i.unit)) i.name: i.unit,
    };
    suggestions.removeWhere(
      (name, unit) => items.any((i) => i.key == PantryStock.keyFor(name, unit)),
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 36),
          children: [
            Text(
              AppStrings.pantryTitle,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 8),
            const Text(AppStrings.pantrySubtitle),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () => edit(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar ingrediente'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final food = await pickFood(context, shopping: true);
                    if (food != null && context.mounted) {
                      await edit(context, name: food.name, unit: food.unit);
                    }
                  },
                  icon: const Icon(Icons.search),
                  label: const Text('Buscar producto'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'En casa · ${items.length}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Tu despensa está vacía. Agregá lo que tenés o elegí un ingrediente del menú.',
                ),
              ),
            for (final item in items)
              Card(
                child: ListTile(
                  title: Text(item.name),
                  subtitle: Text(
                    '${item.quantity.toString().replaceFirst(RegExp(r'\.0$'), '').replaceAll('.', ',')} ${item.unit}',
                  ),
                  onTap: () => edit(context, item: item),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Editar',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => edit(context, item: item),
                      ),
                      IconButton(
                        tooltip: 'Quitar',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text('¿Quitar ${item.name}?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancelar'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Quitar'),
                                ),
                              ],
                            ),
                          );
                          if (ok == true && context.mounted) {
                            state.removeStock(item.key);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            if (suggestions.isNotEmpty) ...[
              Text(
                'Del menú de esta semana',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final e in suggestions.entries)
                    ActionChip(
                      avatar: const Icon(Icons.add, size: 16),
                      label: Text(e.key, overflow: TextOverflow.ellipsis),
                      onPressed: () =>
                          edit(context, name: e.key, unit: e.value),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'Compras descuenta lo que tenés si coinciden el nombre y la unidad (g/kg o ml/l). Actualizá las cantidades después de cocinar. Los cambios se guardan en este dispositivo.',
            ),
          ],
        ),
      ),
    );
  }
}
