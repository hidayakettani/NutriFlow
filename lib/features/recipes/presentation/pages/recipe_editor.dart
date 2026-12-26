import '../../../../kitchen/documents.dart';
import '../../../../shared/widgets/food_picker.dart';
import '../../../../core/services/catalog.dart';

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/app_state.dart';
import '../../../../shared/models/cuisine_type.dart';
import '../../../../shared/models/meal_category.dart';
import '../../../../shared/widgets/recipe_image.dart';
import '../../domain/entities/recipe.dart';

Future<Recipe?> editRecipe(
  BuildContext context,
  NutriFlowState state, {
  Recipe? source,
  Draft? draft,
  bool duplicate = false,
}) async {
  final result = await Navigator.push<Recipe>(
    context,
    MaterialPageRoute(
      builder: (_) => RecipeEditor(
        draft: draft,
        state: state,
        source: source,
        duplicate: duplicate,
      ),
    ),
  );
  if (result != null && (duplicate || source == null) && context.mounted) {
    state.showMine(true);
    state.navigateTo(AppDestination.recipes);
  }
  return result;
}

class RecipeEditor extends StatefulWidget {
  const RecipeEditor({
    super.key,
    required this.state,
    this.source,
    this.draft,
    this.duplicate = false,
  });
  final NutriFlowState state;
  final Recipe? source;
  final Draft? draft;
  final bool duplicate;
  @override
  State<RecipeEditor> createState() => _RecipeEditorState();
}

class _IngredientDraft {
  _IngredientDraft(RecipeIngredient? i)
    : selected = i?.food,
      name = i?.name ?? '',
      quantity = i?.quantity.toString() ?? '',
      unit = i?.unit ?? 'g',
      group = i?.group ?? IngredientGroup.almacen;
  String name, quantity, unit;
  FoodLabel? selected;
  FoodLabel? get food => selected ?? exactFood(name);
  int version = 0;
  IngredientGroup group;
  double? get amount => double.tryParse(quantity.trim().replaceAll(',', '.'));
  RecipeIngredient build() => RecipeIngredient(
    name: name.trim(),
    quantity: amount ?? 0,
    food: food,
    unit: unit,
    group: group,
  );
}

class _RecipeEditorState extends State<RecipeEditor> {
  final form = GlobalKey<FormState>();
  late final Recipe? original = widget.source;
  late final bool editing = original != null && !widget.duplicate;
  late final String id = editing
      ? original!.id
      : 'local_${DateTime.now().microsecondsSinceEpoch}';
  late final rows =
      original?.ingredients.map(_IngredientDraft.new).toList() ??
      [_IngredientDraft(null)];
  late String title = widget.duplicate
      ? '${original!.title} (copia)'
      : original?.title ?? '';
  late String description = original?.description ?? '';
  late String notes = original?.notes ?? '';
  late String steps = original?.steps.join('\n') ?? '';
  late String asset = original?.imageAsset ?? '';
  late Uint8List? bytes = original?.photo;
  late CuisineType cuisine = original?.cuisine ?? CuisineType.argentina;
  late MealCategory category = original?.category ?? MealCategory.almuerzo;
  late final nutrition = original?.nutritionPerServing;
  late final numbers = <String, String>{
    'Porciones': '${original?.defaultServings ?? 1}',
    'Minutos': '${original?.prepMinutes ?? 20}',
    'kcal': nutrition?.calories.toString() ?? '',
    'Proteína (g)': nutrition?.proteinGrams.toString() ?? '',
    'Carbohidratos (g)': nutrition?.carbsGrams.toString() ?? '',
    'Grasas (g)': nutrition?.fatGrams.toString() ?? '',
  };
  @override
  void initState() {
    super.initState();
    final d = widget.draft;
    if (d != null) {
      title = d.title;
      steps = d.steps.join('\n');
      notes = d.extra.join('\n');
      numbers['Porciones'] = '';
      numbers['Minutos'] = '';
      if (d.ingredients.isNotEmpty) {
        rows.clear();
        for (final i in d.ingredients) {
          rows.add(
            _IngredientDraft(null)
              ..name = i.$1
              ..quantity = i.$2
              ..unit = i.$3,
          );
        }
      }
    }
  }

  bool busy = false;
  bool? overrideAuto;
  NutritionInfo? get calculated => estimate(
    rows.map((r) => r.build()),
    int.tryParse(numbers['Porciones']!.trim()) ?? 0,
  );
  bool get automatic =>
      overrideAuto ??
      original?.automatic ??
      rows.any((row) => row.food != null);
  Future<void> choose(_IngredientDraft row) async {
    final f = await pickFood(context, query: row.name);
    if (f == null || !mounted) return;
    setState(() {
      row.selected = f;
      row.name = f.name;
      row.unit = f.unit;
      row.group = f.group;
      row.version++;
      overrideAuto ??= true;
      error = null;
    });
  }

  String? error;
  int number(String key) => int.parse(numbers[key]!.trim());

  Future<void> pick(ImageSource source) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1440,
        maxHeight: 1440,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      if (file == null || !mounted) return;
      if (await file.length() > 10000000) throw const FormatException();
      final data = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(data);
      try {
        final image = (await codec.getNextFrame()).image;
        try {
          if (!mounted) return;
          final offset = await _chooseCrop(data);
          if (offset == null || !mounted) return;
          final size = Size(image.width.toDouble(), image.height.toDouble());
          const target = Size(800, 600);
          final fit = applyBoxFit(BoxFit.cover, size, target);
          final rect = Alignment(
            offset,
            offset,
          ).inscribe(fit.source, Offset.zero & size);
          final recorder = ui.PictureRecorder();
          Canvas(recorder).drawImageRect(
            image,
            rect,
            Offset.zero & target,
            Paint()..filterQuality = FilterQuality.medium,
          );
          final picture = recorder.endRecording();
          final cropped = await picture.toImage(800, 600);
          picture.dispose();
          try {
            final encoded = await cropped.toByteData(
              format: ui.ImageByteFormat.png,
            );
            if (encoded == null) throw const FormatException();
            bytes = encoded.buffer.asUint8List();
            asset = '';
          } finally {
            cropped.dispose();
          }
        } finally {
          image.dispose();
        }
      } finally {
        codec.dispose();
      }
    } catch (_) {
      error = 'No pudimos abrir la foto. Revisá los permisos o probá con otra imagen JPG o PNG.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<double?> _chooseCrop(Uint8List data) {
    double offset = 0;
    return showDialog<double>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Ajustá el encuadre'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 360,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AspectRatio(
                    aspectRatio: 4 / 3,
                    child: Image.memory(
                      data,
                      fit: BoxFit.cover,
                      alignment: Alignment(offset, offset),
                    ),
                  ),
                  Slider(
                    min: -1,
                    max: 1,
                    value: offset,
                    onChanged: (v) => refresh(() => offset = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, offset),
              child: const Text('Usar foto'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> save() async {
    final valid = form.currentState!.validate();
    if (automatic && calculated == null) {
      setState(
        () => error = 'Revisá las porciones, cantidades y unidades. Elegí cada ingrediente del catálogo o usá el modo manual.',
      );
      return;
    }
    if (!valid) {
      setState(() => error = 'Revisá los campos marcados antes de guardar.');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    final recipe = Recipe(
      id: id,
      title: title.trim(),
      description: description.trim(),
      category: category,
      cuisine: cuisine,
      imageAsset: asset,
      photo: bytes,
      notes: notes.trim(),
      prepMinutes: number('Minutos'),
      defaultServings: number('Porciones'),
      automatic: automatic,
      nutritionPerServing: automatic
          ? calculated!
          : NutritionInfo(
              calories: number('kcal'),
              proteinGrams: number('Proteína (g)'),
              carbsGrams: number('Carbohidratos (g)'),
              fatGrams: number('Grasas (g)'),
            ),
      steps: steps
          .split('\n')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      ingredients: rows.map((row) => row.build()).toList(),
      isFavorite: editing && original!.isFavorite,
    );
    final ok = await widget.state.saveRecipe(recipe);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, recipe);
    } else {
      setState(() {
        busy = false;
        error = widget.state.storageError;
      });
    }
  }

  Widget field(
    String label,
    String value,
    ValueChanged<String> change, {
    int lines = 1,
    bool optional = false,
    bool numeric = false,
    String? Function(String)? check,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: TextFormField(
      initialValue: value,
      onChanged: (v) => setState(() {
        change(v);
        error = null;
      }),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      maxLines: lines,
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : lines > 1
          ? TextInputType.multiline
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: (s) => !optional && (s ?? '').trim().isEmpty
          ? 'Completá este campo'
          : check?.call(s ?? ''),
    ),
  );

  Widget choice<T extends Enum>(
    String label,
    T selected,
    List<T> options,
    String Function(T) display,
    ValueChanged<T> change,
  ) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: DropdownButtonFormField<T>(
      initialValue: selected,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: [
        for (final v in options)
          DropdownMenuItem(
            value: v,
            child: Text(display(v), overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (v) {
        if (v != null) setState(() => change(v));
      },
    ),
  );

  Widget numberField(String key) => field(
    key,
    numbers[key]!,
    (s) => numbers[key] = s,
    numeric: true,
    check: (s) {
      final v = int.tryParse(s.trim());
      final min = key == 'Porciones' || key == 'kcal' ? 1 : 0;
      final max = key == 'Porciones' ? 12 : 99999;
      return v == null || v < min || v > max ? 'Entero de $min a $max' : null;
    },
  );

  Widget ingredient(_IngredientDraft row) => Card(
    key: ValueKey((row, row.version)),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: field('Ingrediente', row.name, (v) {
                  row.name = v;
                  row.selected = null;
                }),
              ),
              IconButton(
                tooltip: 'Quitar ingrediente',
                onPressed: rows.length == 1
                    ? null
                    : () => setState(() => rows.remove(row)),
                icon: const Icon(Icons.remove_circle_outline),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => choose(row),
              icon: const Icon(Icons.search),
              label: const Text('Buscar alimento o producto'),
            ),
          ),
          if (row.food case final f?)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: f.image.isEmpty
                  ? null
                  : Image.network(
                      f.image,
                      width: 42,
                      errorBuilder: (_, _, _) =>
                          const Icon(Icons.shopping_bag_outlined),
                    ),
              title: Text(f.name),
              subtitle: Text(
                [
                  '${f.values.first} kcal · ${f.values[1]} g proteína / 100 ${f.unit}',
                  if (f.stores.isNotEmpty) f.stores,
                  if (f.name.startsWith('Huevo ')) '1 unidad ≈ 50 g',
                  if (f.factor(row.unit) == null)
                    'Cambiá la unidad a ${f.unit}.',
                ].join('\n'),
              ),
            )
          else if (row.name.trim().isNotEmpty)
            const Text('Elegí una opción del catálogo para calcular.'),
          Row(
            children: [
              Expanded(
                child: field(
                  'Cantidad',
                  row.quantity,
                  (v) => row.quantity = v,
                  numeric: true,
                  check: (s) {
                    final v = double.tryParse(s.trim().replaceAll(',', '.'));
                    return v == null || !v.isFinite || v <= 0 || v > 1000000
                        ? 'Cantidad inválida'
                        : null;
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: row.unit,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Unidad',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final unit in {
                      'g',
                      'ml',
                      'kg',
                      'l',
                      'u',
                      'hojas',
                      'cda',
                      'cdta',
                      row.unit,
                    })
                      DropdownMenuItem(value: unit, child: Text(unit)),
                  ],
                  onChanged: (s) => setState(() => row.unit = s ?? row.unit),
                ),
              ),
            ],
          ),
          choice(
            'Sección de compras',
            row.group,
            IngredientGroup.values,
            (g) => g.label,
            (v) => row.group = v,
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    );
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Editar receta' : 'Crear receta')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: AbsorbPointer(
                absorbing: busy,
                child: Form(
                  key: form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (bytes != null || asset.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: AspectRatio(
                            aspectRatio: 4 / 3,
                            child: RecipeImage(
                              assetPath: asset,
                              photo: bytes,
                              semanticLabel: 'Foto de la receta',
                            ),
                          ),
                        ),
                      Wrap(
                        spacing: 8,
                        children: [
                          TextButton.icon(
                            onPressed: () => pick(ImageSource.gallery),
                            icon: const Icon(Icons.photo_outlined),
                            label: Text(
                              bytes == null && asset.isEmpty
                                  ? 'Agregar foto (opcional)'
                                  : 'Cambiar foto',
                            ),
                          ),
                          if (Theme.of(context).platform ==
                              TargetPlatform.android)
                            TextButton.icon(
                              onPressed: () => pick(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt_outlined),
                              label: const Text('Cámara'),
                            ),
                          if (bytes != null || asset.isNotEmpty)
                            TextButton(
                              onPressed: () => setState(() {
                                asset = '';
                                bytes = null;
                              }),
                              child: const Text('Quitar foto'),
                            ),
                        ],
                      ),
                      field('Nombre de la receta', title, (v) => title = v),
                      field(
                        'Descripción (opcional)',
                        description,
                        (v) => description = v,
                        optional: true,
                        lines: 2,
                      ),
                      choice(
                        'Comida',
                        category,
                        MealCategory.values,
                        (v) => v.label,
                        (v) => category = v,
                      ),
                      choice(
                        'Cocina',
                        cuisine,
                        CuisineType.values,
                        (v) => v.label,
                        (v) => cuisine = v,
                      ),
                      numberField('Porciones'),
                      numberField('Minutos'),
                      heading('Ingredientes para toda la receta'),
                      for (final row in rows) ingredient(row),
                      OutlinedButton.icon(
                        onPressed: () =>
                            setState(() => rows.add(_IngredientDraft(null))),
                        icon: const Icon(Icons.add),
                        label: const Text('Agregar ingrediente'),
                      ),
                      heading('Preparación'),
                      field(
                        'Un paso por línea',
                        steps,
                        (v) => steps = v,
                        lines: 5,
                      ),
                      field(
                        'Notas personales (opcional)',
                        notes,
                        (v) => notes = v,
                        lines: 2,
                        optional: true,
                      ),
                      heading('Nutrición por porción'),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Calcular con ingredientes'),
                        value: automatic,
                        onChanged: (v) => setState(() {
                          overrideAuto = v;
                          error = null;
                        }),
                      ),
                      if (automatic) ...[
                        if (calculated case final n?)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${n.calories} kcal · ${n.proteinGrams} g de proteína',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge,
                                  ),
                                  Text(
                                    '${n.carbsGrams} g de carbohidratos · ${n.fatGrams} g de grasas',
                                  ),
                                  const Text(
                                    'Estimación por porción · USDA incluye fibra en los carbohidratos. Verificá las etiquetas de los productos.',
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          const Text(
                            'Elegí todos los ingredientes y revisá cantidades, porciones y unidades para ver el total.',
                          ),
                      ] else ...[
                        const Text(
                          'Ingresá valores por porción o elegí alimentos del catálogo para calcularlos.',
                        ),
                        for (final k in numbers.keys.skip(2)) numberField(k),
                      ],
                      if (error != null)
                        Text(
                          error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      if (busy) const LinearProgressIndicator(),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: busy ? null : save,
                        child: const Text('Guardar receta'),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Guardado local en este dispositivo o navegador. Sin sincronización entre dispositivos.',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
