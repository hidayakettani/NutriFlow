import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_state.dart';
import '../../features/recipes/domain/entities/recipe.dart';

Future<void> configurePowder(BuildContext context, NutriFlowState state) async {
  final old = state.powder;
  final form = GlobalKey<FormState>();
  var brand = old?.brand ?? '';
  Uint8List? photo = old?.photo;
  String? error;
  final values = <double?>[
    old?.grams,
    ...?old?.perScoop,
    if (old == null) ...[null, null, null, null],
  ];
  const labels = [
    'Peso de un scoop (g)',
    'Energía (kcal)',
    'Proteína (g)',
    'Carbohidratos (g)',
    'Grasas (g)',
  ];
  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, refresh) => AlertDialog(
        title: const Text('Mi proteína'),
        content: SingleChildScrollView(
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Copiá los valores de la etiqueta para un scoop, no para 100 g.',
                ),
                TextFormField(
                  initialValue: brand,
                  decoration: const InputDecoration(labelText: 'Marca y sabor'),
                  onChanged: (v) => brand = v.trim(),
                  validator: (v) => brand.isEmpty ? 'Escribí la marca' : null,
                ),
                for (var i = 0; i < 5; i++)
                  TextFormField(
                    initialValue: values[i]?.toString(),
                    decoration: InputDecoration(labelText: labels[i]),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (v) => values[i] = double.tryParse(
                      v.trim().replaceAll(',', '.'),
                    ),
                    validator: (_) {
                      final v = values[i];
                      if (v == null ||
                          !v.isFinite ||
                          v < 0 ||
                          v > (i == 1 ? 5000 : 500) ||
                          i < 3 && v == 0) {
                        return 'Revisá el valor';
                      }
                      if (i > 1 && v > (values[0] ?? 0)) {
                        return 'Supera el peso del scoop';
                      }
                      return null;
                    },
                  ),
                if (photo != null)
                  Image.memory(
                    photo!,
                    height: 80,
                    errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
                  ),
                TextButton.icon(
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: Text(photo == null ? 'Agregar foto' : 'Cambiar foto'),
                  onPressed: () async {
                    try {
                      final file = await ImagePicker().pickImage(
                        source: ImageSource.gallery,
                        maxWidth: 640,
                        maxHeight: 640,
                        imageQuality: 80,
                      );
                      if (file == null) return;
                      final data = await file.readAsBytes();
                      if (data.length > 2000000) throw const FormatException();
                      if (ctx.mounted) {
                        refresh(() {
                          photo = data;
                          error = null;
                        });
                      }
                    } catch (_) {
                      if (ctx.mounted) {
                        refresh(
                          () => error = 'Probá con otra foto de menos de 2 MB.',
                        );
                      }
                    }
                  },
                ),
                if (photo != null)
                  TextButton(
                    onPressed: () => refresh(() => photo = null),
                    child: const Text('Quitar foto'),
                  ),
                if (error != null) Text(error!),
              ],
            ),
          ),
        ),
        actions: [
          if (old != null)
            TextButton(
              onPressed: () {
                state.setPowder(null);
                Navigator.pop(ctx);
              },
              child: const Text('Quitar producto'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (!form.currentState!.validate()) return;
              final macros = values
                  .skip(2)
                  .cast<double>()
                  .reduce((a, b) => a + b);
              if (macros > values.first! + 1) {
                refresh(
                  () => error = 'Revisá los gramos de los tres nutrientes. Superan el peso de la medida.',
                );
                return;
              }
              state.setPowder(
                ProteinPowder(
                  brand,
                  values.first!,
                  values.skip(1).cast<double>().toList(),
                  photo: photo,
                ),
              );
              Navigator.pop(ctx);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    ),
  );
}

Future<Recipe?> chooseProtein(
  BuildContext context,
  NutriFlowState state,
  Recipe recipe,
) async {
  if (state.powder == null) await configurePowder(context, state);
  final p = state.powder;
  if (!context.mounted || p == null) return null;
  var scoops = 1.0;
  return showDialog<Recipe>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, refresh) {
        final copy = p.variant(recipe, scoops);
        final n = copy.nutritionPerServing;
        return AlertDialog(
          title: Text(p.brand),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Scoops por porción'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final v in [.5, 1.0, 2.0])
                      ChoiceChip(
                        label: Text(v == .5 ? '½' : '${v.toInt()}'),
                        selected: scoops == v,
                        onSelected: (_) => refresh(() => scoops = v),
                      ),
                  ],
                ),
                Text('Agregás ${p.grams * scoops} g de polvo por porción.'),
                const SizedBox(height: 12),
                Text(
                  '${n.calories} kcal · ${n.proteinGrams} g de proteína',
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
                const Text(
                  'Total estimado por porción. Se guarda en Mis recetas sin cambiar la original.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, copy),
              child: const Text('Guardar copia'),
            ),
          ],
        );
      },
    ),
  );
}
