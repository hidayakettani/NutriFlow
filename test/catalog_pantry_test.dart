import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutriflow/app/app_state.dart';
import 'package:nutriflow/core/services/store_catalog.dart';
import 'package:nutriflow/shared/widgets/food_picker.dart';
import 'package:nutriflow/features/pantry/presentation/pages/pantry_page.dart';
import 'package:nutriflow/shared/models/cuisine_type.dart';

void main() {
  test('72 house recipes with distinct images and the planned mix', () {
    final recipes = NutriFlowState().allRecipes;
    expect(recipes.length, 72);
    expect(recipes.map((r) => r.id).toSet().length, 72);
    expect(recipes.map((r) => r.imageAsset).toSet().length, 72);
    for (final r in recipes) {
      expect(File(r.imageAsset).lengthSync(), greaterThan(1000));
      expect(r.steps.length, greaterThanOrEqualTo(3));
      expect(r.ingredients.every((i) => i.quantity > 0), isTrue);
      expect(r.nutritionPerServing.calories, greaterThan(0));
    }
    expect(
      [
        for (final c in CuisineType.values)
          recipes.where((r) => r.cuisine.matches(c)).length,
      ],
      [18, 24, 8, 6, 5, 5, 10, 8, 12],
    );
  });
  test('pantry covers part or all, rejects duplicates, restores shopping on delete', () {
    final s = NutriFlowState(initialDate: DateTime(2026, 12, 21));
    const yogurt = 'Yogur griego natural';
    final key = PantryStock.keyFor(yogurt, 'g');
    item() => s.buildShoppingItems().firstWhere((i) => i.name == yogurt);
    expect(s.stock, isEmpty);
    expect(s.setStock(const PantryStock(yogurt, .12, 'kg')), isTrue);
    expect(item().quantityLabel, '80 g');
    expect(
      s.setStock(const PantryStock('YOGUR GRIEGO NATURAL', 400, 'g')),
      isFalse,
    );
    expect(
      s.setStock(const PantryStock(yogurt, 200, 'g'), previousKey: key),
      isTrue,
    );
    expect(item().inPantry, isTrue);
    s.removeStock(key);
    expect(item().quantityLabel, '200 g');
    expect(item().inPantry, isFalse);
  });
  testWidgets('each supermarket immediately replaces USDA without typing', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (ctx) => TextButton(
              onPressed: () => pickFood(ctx, shopping: true),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    for (final e in storeCatalog.entries) {
      expect(
        e.value.every(
          (p) =>
              p.complete &&
              p.stores == e.key &&
              p.image.startsWith('https://images.openfoodfacts.org/'),
        ),
        isTrue,
      );
      await t.tap(find.text(e.key));
      await t.pumpAndSettle();
      expect(find.text(e.value.first.name), findsOneWidget);
      expect(find.textContaining('Básicos sin conexión'), findsNothing);
    }
  });
  testWidgets('pantry entry with decimal comma and delete confirmation', (
    t,
  ) async {
    final s = NutriFlowState();
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListenableBuilder(
            listenable: s,
            builder: (_, _) => PantryPage(state: s),
          ),
        ),
      ),
    );
    await t.tap(find.text('Agregar ingrediente'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).first, 'Arroz');
    await t.enterText(find.byType(TextFormField).last, '55,5');
    await t.tap(find.text('Guardar'));
    await t.pumpAndSettle();
    expect(s.stock.single.quantity, 55.5);
    await t.tap(find.byTooltip('Quitar'));
    await t.pumpAndSettle();
    await t.tap(find.text('Quitar'));
    await t.pumpAndSettle();
    expect(s.stock, isEmpty);
  });
}
