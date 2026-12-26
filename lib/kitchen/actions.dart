import 'package:material_ui/material_ui.dart';

import '../app/app_state.dart';
import '../features/recipes/domain/entities/recipe.dart';
import 'plan.dart';
import 'guide.dart';
import 'documents.dart';

Future<void> rate(
  BuildContext context,
  NutriFlowState state,
  Recipe recipe,
) async {
  int stars = 0;
  String note = '';
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, refresh) => AlertDialog(
        title: const Text('¿Cómo salió?'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                children: [
                  for (int i = 1; i <= 5; i++)
                    IconButton(
                      tooltip: '$i de 5',
                      onPressed: () => refresh(() => stars = i),
                      icon: Icon(
                        i <= stars ? Icons.star : Icons.star_border,
                        color: const Color(0xffBD592F),
                      ),
                    ),
                ],
              ),
              TextField(
                maxLength: 600,
                maxLines: 3,
                onChanged: (v) => note = v,
                decoration: const InputDecoration(
                  labelText: 'Para la próxima vez',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    ),
  );
  if (ok == true && (stars > 0 || note.trim().isNotEmpty)) {
    state.review(recipe.id, stars, note);
  }
}

class RecipeTools extends StatelessWidget {
  const RecipeTools(this.state, this.recipe, this.servings, {super.key});
  final NutriFlowState state;
  final Recipe recipe;
  final int servings;
  @override
  Widget build(BuildContext context) {
    final d = Dish(recipe, {'Hoy': servings});
    final notes = state.reviews(recipe.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          children: [
            FilledButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => Guide([d])),
              ),
              icon: const Icon(Icons.soup_kitchen_outlined),
              label: const Text('Modo cocina'),
            ),
            IconButton(
              tooltip: 'Valorar y comentar',
              onPressed: () => rate(context, state, recipe),
              icon: const Icon(Icons.star_outline),
            ),
            IconButton(
              tooltip: 'Exportar receta en PDF',
              onPressed: () => exportPdf(context, recipe.title, dishLines(d)),
              icon: const Icon(Icons.picture_as_pdf_outlined),
            ),
            if (canExportWord)
              IconButton(
                tooltip: 'Exportar receta en Word',
                icon: const Icon(Icons.description_outlined),
                onPressed: () =>
                    exportWord(context, recipe.title, dishLines(d)),
              ),
          ],
        ),
        if (notes.isNotEmpty)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text('Mis comentarios (${notes.length})'),
            children: [
              for (final n in notes)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text("${n['date']}   ${'★' * (n['stars'] as int)}"),
                  subtitle: Text(n['memo']),
                ),
            ],
          ),
        const SizedBox(height: 12),
      ],
    );
  }
}

Future<void> savePlan(
  BuildContext context,
  NutriFlowState state,
  List<Dish> dishes,
) async {
  String name = '', memo = '';
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Guardar selección'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              autofocus: true,
              maxLength: 64,
              onChanged: (v) => name = v.trim(),
              decoration: const InputDecoration(
                labelText: 'Nombre',
                hintText: 'Semana 1',
              ),
            ),
            TextField(
              maxLength: 600,
              maxLines: 3,
              onChanged: (v) => memo = v,
              decoration: const InputDecoration(
                labelText: 'Notas de la tanda (opcional)',
              ),
            ),
          ],
        ),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Volver'),
        ),
        FilledButton(
          onPressed: () {
            if (name.isNotEmpty) Navigator.pop(ctx, true);
          },
          child: const Text('Guardar'),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  state.saveCollection(name, [for (final d in dishes) d.save()], memo: memo);
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text('$name · Guardado en Historial')));
}

class Session extends StatelessWidget {
  const Session(this.state, this.dishes, this.scope, {super.key});
  final NutriFlowState state;
  final List<Dish> dishes;
  final String scope;
  @override
  Widget build(BuildContext context) {
    if (dishes.isEmpty) {
      return const Text('Elegí al menos una receta para empezar.');
    }
    final supplies = shopping(dishes);
    final exportLines = [
      'Lista de compras',
      ...supplies.map((s) => s.total),
      for (final d in dishes) ...['', d.recipe.title, ...dishLines(d)],
    ];
    final minutes = dishes.fold<int>(0, (n, d) => n + d.recipe.prepMinutes);
    final portions = dishes.fold<int>(0, (n, d) => n + d.count);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: theme.colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$portions porciones · ${minutes ~/ 60 > 0 ? "${minutes ~/ 60} h " : ""}${minutes % 60} min',
                  style: theme.textTheme.titleLarge,
                ),
                const Text(
                  'Tiempo estimado en serie, una preparación por receta. Podés aprovechar las esperas en Modo cocina.',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  children: [
                    FilledButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => Guide(dishes)),
                      ),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Modo cocina'),
                    ),
                    if (!scope.startsWith('saved'))
                      IconButton(
                        tooltip: 'Guardar selección',
                        onPressed: () => savePlan(context, state, dishes),
                        icon: const Icon(Icons.bookmark_add_outlined),
                      ),
                    IconButton(
                      tooltip: 'Exportar tanda en PDF',
                      onPressed: () =>
                          exportPdf(context, 'Cocinar en tandas', exportLines),
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                    ),
                    if (canExportWord)
                      IconButton(
                        tooltip: 'Exportar tanda en Word',
                        icon: const Icon(Icons.description_outlined),
                        onPressed: () => exportWord(
                          context,
                          'Cocinar en tandas',
                          exportLines,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Card(
          child: ExpansionTile(
            title: const Text('Compras para esta tanda'),
            subtitle: Text(
              '${supplies.length} ingredientes · cantidades totales',
            ),
            children: [
              for (final s in supplies)
                ListTile(
                  title: Text(s.total),
                  subtitle: s.parts.length > 1 ? Text(s.split) : null,
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text('Porciones y tuppers', style: theme.textTheme.titleLarge),
        const Text(
          'Marcá cada grupo al terminar de repartirlo. Planificá la conservación según las notas de cada receta; decidí qué porciones conservar o congelar.',
        ),
        for (final d in dishes)
          Card(
            child: ExpansionTile(
              title: Text(d.recipe.title),
              subtitle: Text(
                '${d.count} porciones · ${d.recipe.prepMinutes} min',
              ),
              expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
              childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              children: [
                for (final b in d.boxes.entries)
                  Builder(
                    builder: (context) {
                      final key = '$scope|${d.recipe.id}|${b.key}|${b.value}';
                      return CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('${b.key} × ${b.value}'),
                        value: state.isPacked(key),
                        onChanged: (v) => state.markPacked(key, v!),
                      );
                    },
                  ),
                const Divider(),
                for (final i in d.ingredients) Text(ingredient(i)),
                const Divider(),
                for (final v in tasks(d))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('${v.index + 1}. ${v.text}'),
                  ),
                if (d.recipe.notes.isNotEmpty) Text(d.recipe.notes),
              ],
            ),
          ),
      ],
    );
  }
}

void openCollection(BuildContext context, NutriFlowState state, Map p) {
  final dishes = [for (final item in p['dishes']) Dish.read(item)];
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text(p['title'])),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if ((p['memo'] as String? ?? '').isNotEmpty)
                  Text(p['memo'] as String),
                const Text(
                  'Versión guardada de las recetas, sin copia de fotos personales.',
                ),
                ListenableBuilder(
                  listenable: state,
                  builder: (_, _) => Session(state, dishes, 'saved-${p["id"]}'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> chooseDishes(
  BuildContext context,
  NutriFlowState state,
  List<Recipe> recipes,
) async {
  final picked = <Recipe, int>{};
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, refresh) => AlertDialog(
        title: const Text('Armá tu tanda (hasta 5 recetas)'),
        content: SizedBox(
          width: 480,
          height: 410,
          child: ListView.builder(
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              final r = recipes[index];
              return Column(
                children: [
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: picked.containsKey(r),
                    onChanged: !picked.containsKey(r) && picked.length >= 5
                        ? null
                        : (v) => refresh(() {
                            if (v == true) {
                              if (picked.length < 5) picked[r] = 1;
                            } else {
                              picked.remove(r);
                            }
                          }),
                    title: Text(r.title),
                  ),
                  if (picked.containsKey(r))
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          onPressed: picked[r]! > 1
                              ? () => refresh(() => picked[r] = picked[r]! - 1)
                              : null,
                          icon: const Icon(Icons.remove),
                        ),
                        Text('${picked[r]} porciones'),
                        IconButton(
                          onPressed: picked[r]! < 12
                              ? () => refresh(() => picked[r] = picked[r]! + 1)
                              : null,
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: picked.isEmpty ? null : () => Navigator.pop(ctx, true),
            child: Text('Preparar (${picked.length})'),
          ),
        ],
      ),
    ),
  );
  if (ok != true || !context.mounted) return;
  final list = [
    for (final entry in picked.entries) Dish(entry.key, {'Tanda': entry.value}),
  ];
  final scope = 'manual-${DateTime.now().microsecondsSinceEpoch}';
  await Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Mi tanda')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ListenableBuilder(
                  listenable: state,
                  builder: (_, _) => Session(state, list, scope),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
