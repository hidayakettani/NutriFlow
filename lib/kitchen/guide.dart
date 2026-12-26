import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../shared/widgets/recipe_image.dart';
import 'plan.dart';

class Guide extends StatefulWidget {
  const Guide(this.dishes, {super.key});
  final List<Dish> dishes;
  @override
  State<Guide> createState() => _GuideState();
}

class Clock {
  Clock(int seconds, {DateTime Function()? now})
    : left = seconds,
      now = now ?? DateTime.now;
  final DateTime Function() now;
  int left;
  DateTime? end;
  bool notified = false;
  int get seconds => end == null
      ? left
      : ((end!.difference(now()).inMilliseconds / 1000).ceil()).clamp(0, 86400);
  void toggle() {
    left = seconds;
    end = end == null ? now().add(Duration(seconds: left)) : null;
  }

  String get label =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

class _GuideState extends State<Guide> {
  late final groups =
      widget.dishes.map(tasks).where((g) => g.isNotEmpty).toList()..sort(
        (a, b) => b.first.dish.recipe.prepMinutes.compareTo(
          a.first.dish.recipe.prepMinutes,
        ),
      );
  late final all = groups.expand((g) => g).toList();
  final done = <Task>{};
  final clocks = <Task, Clock>{};
  final prepared = <String>{};
  late final common = shopping(widget.dishes)
      .where((i) => i.parts.length > 1)
      .toList();
  late bool prep = common.isNotEmpty;
  late Task? current = recommended(available);
  bool leaving = false;
  late final Timer pulse;
  List<Task> get available => [
    for (final g in groups)
      if (g.any((t) => !done.contains(t)))
        g.firstWhere((t) => !done.contains(t)),
  ];
  @override
  void initState() {
    super.initState();
    pulse = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !clocks.values.any((c) => c.end != null)) return;
      for (final e in clocks.entries) {
        if (e.value.seconds == 0 && !e.value.notified) {
          e.value.left = 0;
          e.value.end = null;
          e.value.notified = true;
          SystemSound.play(SystemSoundType.alert);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('¡Tiempo! Revisá ${e.key.dish.recipe.title}.'),
            ),
          );
        }
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    pulse.cancel();
    super.dispose();
  }

  Future<void> start(Task t) async {
    var field = t.minutes?.toString() ?? '';
    final n = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Temporizador'),
        content: TextFormField(
          initialValue: field,
          onChanged: (v) => field = v,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Minutos (1–720)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () {
              final n = int.tryParse(field) ?? 0;
              if (n >= 1 && n <= 720) Navigator.pop(ctx, n);
            },
            child: const Text('Iniciar'),
          ),
        ],
      ),
    );
    if (n != null && mounted) {
      setState(() => clocks[t] = Clock(n * 60)..toggle());
    }
  }

  void finish(Task t) {
    setState(() {
      done.add(t);
      clocks.remove(t);
      final pending = available;
      current =
          pending.where((v) => v.dish == t.dish).firstOrNull ??
          recommended(pending.where((v) => !clocks.containsKey(v))) ??
          pending.firstOrNull;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = current;
    final theme = Theme.of(context);
    final pending = available;
    final other = recommended(
      pending.where(
        (v) =>
            v != t &&
            !clocks.containsKey(v) &&
            (v.equipment == null ||
                !clocks.keys.any((active) => active.equipment == v.equipment)),
      ),
    );
    final running = t == null ? null : clocks[t];
    return PopScope(
      canPop: clocks.isEmpty || leaving,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || leaving) return;
        final exit = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('¿Salir y cancelar los temporizadores?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Seguir cocinando'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Salir'),
              ),
            ],
          ),
        );
        if (exit == true && mounted) {
          setState(() {
            leaving = true;
            clocks.clear();
          });
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) Navigator.of(context).pop();
          });
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Modo cocina')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 42),
              children: [
                if (prep) ...[
                  Text(
                    'Prepará una sola vez',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const Text(
                    'Medí el total y separá lo que lleva cada plato. Si cambia el corte o la cocción, preparalo por separado. Cuando llegues al paso, no repitas lo que ya preparaste.',
                  ),
                  for (final s in common)
                    Card(
                      child: CheckboxListTile(
                        value: prepared.contains(s.total),
                        onChanged: (v) => setState(() {
                          if (v == true) {
                            prepared.add(s.total);
                          } else {
                            prepared.remove(s.total);
                          }
                        }),
                        title: Text(s.total),
                        subtitle: Text(
                          s.sharedCut == null
                              ? s.split
                              : '${s.split}\nCorte compartido: ${s.sharedCut}. Confirmá que corresponda a todos los platos.',
                        ),
                      ),
                    ),
                  FilledButton(
                    onPressed: () => setState(() => prep = false),
                    child: const Text('Empezar a cocinar'),
                  ),
                ] else if (t == null) ...[
                  const Icon(Icons.task_alt, size: 52),
                  Text('¡Todo listo!', style: theme.textTheme.headlineMedium),
                  for (final d in widget.dishes)
                    Card(
                      child: ListTile(
                        title: Text(d.recipe.title),
                        subtitle: Text(d.label),
                      ),
                    ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Volver'),
                  ),
                ] else ...[
                  Text('${done.length} de ${all.length} pasos listos'),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: done.length / all.length),
                  for (final e in clocks.entries)
                    Card(
                      color: e.value.seconds == 0
                          ? theme.colorScheme.errorContainer
                          : null,
                      child: ListTile(
                        onTap: () => setState(() => current = e.key),
                        title: Text(e.key.dish.recipe.title),
                        subtitle: Text(
                          e.value.seconds == 0
                              ? '¡Tiempo! Revisá el paso.'
                              : e.value.label,
                          style: theme.textTheme.titleLarge,
                        ),
                        trailing: Wrap(
                          children: [
                            if (e.value.seconds > 0)
                              IconButton(
                                tooltip: e.value.end == null
                                    ? 'Continuar'
                                    : 'Pausar',
                                onPressed: () => setState(e.value.toggle),
                                icon: Icon(
                                  e.value.end == null
                                      ? Icons.play_arrow
                                      : Icons.pause,
                                ),
                              ),
                            IconButton(
                              tooltip: 'Cancelar reloj',
                              onPressed: () =>
                                  setState(() => clocks.remove(e.key)),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 14),
                  if (pending.length > 1)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final v in pending)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(v.dish.recipe.title),
                                selected: t == v,
                                onSelected: (_) => setState(() => current = v),
                              ),
                            ),
                        ],
                      ),
                    ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: SizedBox(
                                  width: 72,
                                  height: 72,
                                  child: RecipeImage(
                                    assetPath: t.dish.recipe.imageAsset,
                                    photo: t.dish.recipe.photo,
                                    semanticLabel: t.dish.recipe.title,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  t.dish.recipe.title,
                                  style: theme.textTheme.titleLarge,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'PASO ${t.index + 1}  ·  ${t.dish.count} porción(es)',
                            style: theme.textTheme.labelLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(t.text, style: theme.textTheme.headlineSmall),
                          if (t.equipment != null)
                            Text('Utensilio: ${t.equipment}'),
                          if (running?.seconds == 0)
                            const Text(
                              'Revisá el punto de cocción antes de marcar listo.',
                            ),
                          ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            title: const Text('Cantidades y pasos'),
                            children: [
                              for (final i in t.dish.ingredients)
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(ingredient(i)),
                                ),
                              const Divider(),
                              for (final v in all.where(
                                (v) => v.dish == t.dish,
                              ))
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(
                                    done.contains(v)
                                        ? Icons.check_circle
                                        : v == t
                                        ? Icons.arrow_forward
                                        : Icons.circle_outlined,
                                  ),
                                  title: Text(v.text),
                                ),
                            ],
                          ),
                          if (!clocks.containsKey(t))
                            OutlinedButton.icon(
                              onPressed: () => start(t),
                              icon: const Icon(Icons.timer_outlined),
                              label: Text(
                                t.minutes == null
                                    ? 'Poner temporizador'
                                    : 'Temporizador · ${t.minutes} min',
                              ),
                            ),
                          FilledButton.icon(
                            onPressed: (clocks[t]?.seconds ?? 0) > 0
                                ? null
                                : () => finish(t),
                            icon: const Icon(Icons.check),
                            label: const Text('Paso listo'),
                          ),
                          if (t.index > 0 && !clocks.containsKey(t))
                            TextButton(
                              onPressed: () => setState(() {
                                final previous = all[all.indexOf(t) - 1];
                                current = previous;
                                done.remove(previous);
                              }),
                              child: const Text('Paso anterior'),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (other != null &&
                      t.wait &&
                      running != null &&
                      running.end != null &&
                      running.seconds > 0)
                    Card(
                      color: theme.colorScheme.primaryContainer,
                      child: ListTile(
                        title: Text(
                          'Mientras tanto · ${other.dish.recipe.title}',
                        ),
                        subtitle: Text(
                          'Solo si es seguro y podés supervisar la cocción. ${other.text}',
                        ),
                        trailing: const Icon(Icons.arrow_forward),
                        onTap: () => setState(() => current = other),
                      ),
                    ),
                  if (common.isNotEmpty)
                    TextButton(
                      onPressed: () => setState(() => prep = true),
                      child: const Text('Ver ingredientes compartidos'),
                    ),
                  const Text(
                    'Mantené esta pantalla abierta para recibir los avisos. El reloj no termina el paso por vos.',
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
