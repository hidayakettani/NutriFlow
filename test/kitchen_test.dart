import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nutriflow/core/services/cloud.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutriflow/app/app_state.dart';
import 'package:nutriflow/kitchen/guide.dart';
import 'package:nutriflow/kitchen/actions.dart';
import 'package:nutriflow/kitchen/documents.dart';
import 'package:nutriflow/kitchen/plan.dart';
import 'package:nutriflow/features/recipes/domain/entities/recipe_filter.dart';
import 'package:nutriflow/shared/models/meal_category.dart';
import 'package:nutriflow/features/batch_cooking/presentation/pages/batch_cooking_page.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:file_selector/file_selector.dart';

void main() {
  final date = DateTime(2026, 12, 21);
  final s = NutriFlowState(initialDate: date);
  final salmon = Dish(s.recipeById('salmon_teriyaki')!, {'Lun': 2});
  test('Spanish requests compose limits, meal types, and ingredients', () {
    final hits = s.searchRecipes(
      s.allRecipes,
      const RecipeFilter(searchQuery: 'Quiero 3 cenas de menos de 650 kcal'),
    );
    expect(hits.length, 3);
    expect(
      hits.every(
        (r) =>
            r.category == MealCategory.cena &&
            r.nutritionPerServing.calories < 650,
      ),
      isTrue,
    );
    expect(
      s.searchRecipes(
        s.allRecipes,
        const RecipeFilter(searchQuery: 'recetas con salmón y arroz'),
      ),
      isNotEmpty,
    );
  });
  test('Prep periods partition portions and never double count', () {
    final all = weekDishes(s, 0);
    int total(List<Dish> dishes) => dishes.fold(0, (n, d) => n + d.count);
    expect(total(all), total(weekDishes(s, 1)) + total(weekDishes(s, 2)));
    expect(shopping(all).any((a) => a.parts.length > 1), isTrue);
    expect(tasks(salmon).where((v) => v.minutes == 3).length, 2);
    expect(
      salmon.ingredients.first.quantity,
      salmon.recipe.ingredients.first.quantity * 2,
    );
  });
  test('Notes, packed state and named plans survive restart', () async {
    final db = await newDatabaseFactoryMemory().openDatabase('p');
    addTearDown(db.close);
    final current = await LocalLibrary(db).load();
    current.review('a', 4, 'uno');
    current.review('a', 5, 'dos');
    current.markPacked('a', true);
    current.saveCollection('Semana 1', [salmon.save()]);
    await current.flushed;
    final back = await LocalLibrary(db).load();
    expect(back.reviews('a').length, 2);
    expect(back.isPacked('a'), isTrue);
    expect(Dish.read(back.plans.single['dishes'][0]).count, 2);
  });
  test('Independent clocks pause, resume and expire using wall time', () {
    var now = DateTime(2026, 12, 21);
    final one = Clock(60, now: () => now)..toggle();
    final two = Clock(120, now: () => now)..toggle();
    now = now.add(const Duration(seconds: 20));
    one.toggle();
    now = now.add(const Duration(seconds: 30));
    expect(one.seconds, 40);
    expect(two.seconds, 70);
    one.toggle();
    now = now.add(const Duration(seconds: 41));
    expect(one.seconds, 0);
    expect(two.seconds, 29);
  });
  test('No invented duration and no unattended stovetop recommendation', () {
    expect(Task(salmon, 0, 'Herví 5 minutos').wait, isFalse);
    expect(Task(salmon, 0, 'Horneá durante 20 minutos').wait, isTrue);
    expect(Task(salmon, 0, 'Horneá durante 10 a 15 minutos').minutes, isNull);
    expect(Task(salmon, 0, 'Reposá durante 1 hora').minutes, 60);
  });
  test(
    'Cloud snapshot transfers notebook without replacing device library',
    () async {
      final db1 = await newDatabaseFactoryMemory().openDatabase('cloud1');
      final db2 = await newDatabaseFactoryMemory().openDatabase('cloud2');
      addTearDown(db1.close);
      addTearDown(db2.close);
      Map<String, dynamic>? payload;
      Cloud api() => Cloud(
        url: 'https://test.supabase.co',
        key: 'sb_publishable_test',
        client: MockClient((r) async {
          if (r.method == 'POST') {
            payload = jsonDecode(r.body)['snapshot'] as Map<String, dynamic>;
            return http.Response('1', 200);
          }
          return http.Response(
            jsonEncode(
              payload == null
                  ? []
                  : [
                      {'revision': 1, 'payload': payload},
                    ],
            ),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      )..owner = 'test-owner';
      final library = LocalLibrary(db1, cloud: api());
      final first = await library.load();
      first.review(salmon.recipe.id, 5, 'Una nota');
      first.saveCollection('Semana', [
        salmon.save(),
      ], memo: 'Congelar una porción');
      first.markPacked('a', true);
      await first.flushed;
      await library.synchronize();
      final device = await LocalLibrary(db2).load();
      device.updateProfileName('Local');
      await device.flushed;
      final second = await LocalLibrary(db2, cloud: api()).synchronize();
      expect(second!.reviews(salmon.recipe.id).single['memo'], 'Una nota');
      expect(second.plans.single['memo'], 'Congelar una porción');
      expect(second.isPacked('a'), isTrue);
      expect((await LocalLibrary(db2).load()).profileName, 'Local');
    },
  );
  test(
    'Word export round trips as structurally valid editable recipe text',
    () async {
      final data = makeWord('Salmón & arroz', [
        'Ingredientes',
        '150 g de arroz',
        'Preparación',
        'Herví.',
      ]);
      final text = await fileText(XFile.fromData(data, path: 'receta.docx'));
      final draft = Draft(text);
      expect(draft.title, 'Salmón & arroz');
      expect(draft.ingredients.single, ('arroz', '150', 'g'));
      expect(draft.steps.single, 'Herví.');
    },
  );
  testWidgets('Export a real PDF and read text back', (tester) async {
    final data = await makePdf('Salmón', dishLines(salmon));
    expect(data.length, greaterThan(1000));
    final text = await fileText(XFile.fromData(data, path: 'receta.pdf'));
    expect(text, contains('Ingredientes'));
  });
  test('Word-style lines stay editable without invented amounts', () {
    final d = Draft(
      'Arroz\nIngredientes\n150 g de arroz\nSal\nPreparación\nHerví.',
    );
    expect(d.ingredients.first, ('arroz', '150', 'g'));
    expect(d.ingredients.last.$2, isEmpty);
    expect(d.steps.single, 'Herví.');
  });
  testWidgets('Phone batch, cooking and timer controls', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: BatchCookingPage(state: s)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Domingo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modo cocina'));
    await tester.pumpAndSettle();
    if (find.text('Empezar a cocinar').evaluate().isNotEmpty) {
      await tester.ensureVisible(find.text('Empezar a cocinar'));
      await tester.tap(find.text('Empezar a cocinar'));
      await tester.pumpAndSettle();
    }
    expect(find.byType(Guide), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(MaterialApp(home: Guide([salmon])));
    await tester.pumpAndSettle();
    expect(find.text('Paso listo'), findsOneWidget);
    await tester.ensureVisible(find.byIcon(Icons.timer_outlined));
    await tester.tap(find.byIcon(Icons.timer_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '3');
    await tester.tap(find.text('Iniciar'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byTooltip('Pausar'), findsOneWidget);
    await tester.tap(find.byTooltip('Pausar'));
    await tester.pump();
    expect(find.byTooltip('Continuar'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('Two timers can coexist across recipe switches', (tester) async {
    tester.view.physicalSize = const Size(1000, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final second = Dish(
      s.allRecipes.firstWhere(
        (r) =>
            r.id != salmon.recipe.id &&
            r.steps.isNotEmpty &&
            !shopping([
              salmon,
              Dish(r, {'Hoy': 1}),
            ]).any((i) => i.parts.length > 1),
      ),
      {'Hoy': 1},
    );
    await tester.pumpWidget(MaterialApp(home: Guide([salmon, second])));
    await tester.pumpAndSettle();
    Future<void> start() async {
      await tester.ensureVisible(find.byIcon(Icons.timer_outlined));
      await tester.tap(find.byIcon(Icons.timer_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '5');
      await tester.tap(find.text('Iniciar'));
      await tester.pumpAndSettle();
    }

    await start();
    final chips = find.byType(ChoiceChip);
    final others = chips.evaluate().where(
      (e) => !(e.widget as ChoiceChip).selected,
    );
    await tester.tap(find.byWidget(others.single.widget));
    await tester.pumpAndSettle();
    await start();
    expect(find.byTooltip('Pausar'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Pausar').first);
    await tester.pump();
    expect(find.byTooltip('Continuar'), findsOneWidget);
    expect(find.byTooltip('Pausar'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('Personal recipe review action fits on phone', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: RecipeTools(s, salmon.recipe, 1))),
    );
    await tester.tap(find.byTooltip('Valorar y comentar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('5 de 5'));
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(s.reviews(salmon.recipe.id).first['stars'], 5);
  });
}
