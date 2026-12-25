import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutriflow/app/app_state.dart';
import 'package:nutriflow/core/services/catalog.dart';
import 'package:nutriflow/core/services/open_food_facts_contract.dart';
import 'package:nutriflow/features/recipes/domain/entities/recipe.dart';
import 'package:nutriflow/features/recipes/data/recipe_codec.dart';
import 'package:nutriflow/features/recipes/presentation/pages/recipe_editor.dart';

RecipeIngredient item(String name, double quantity, [String unit = 'g']) =>
    RecipeIngredient(
      name: name,
      quantity: quantity,
      unit: unit,
      food: exactFood(name),
      group: IngredientGroup.almacen,
    );
void main() {
  test(
    'Distinguish raw and cooked foods, scale once and reject partial totals',
    () {
      final batch = [
        item('Pechuga de pollo cruda', 150),
        item('Arroz blanco crudo', 100),
        item('Aceite de oliva', 10),
      ];
      expect(estimate(batch, 2)!.calories, 317);
      expect(estimate(batch, 2)!.proteinGrams, 20);
      expect(
        estimate([item('arroz blanco cocido', .1, 'kg')], 1)!.calories,
        130,
      );
      expect(estimate([item('huevo', 2, 'u')], 1)!.calories, 143);
      expect(estimate([...batch, item('misterio', 2)], 1), isNull);
      expect(estimate([item('aceite de oliva', 1, 'cda')], 1), isNull);
      expect(estimate(batch, 0), isNull);
      expect(exactFood('aguacate')!.name, 'Palta');
      expect(
        catalog.every(
          (f) =>
              f.values.length == 4 &&
              f.values.every((v) => v.isFinite && v >= 0),
        ),
        isTrue,
      );
    },
  );
  test(
    'Community results with incomplete nutrition do not silently become zero',
    () {
      final data = {
        'product_name': 'Avena',
        'stores': ['mercadona'],
        'code': '8480000094575',
        'brands': ['xx:hacendado'],
        'nutriments': {
          'energy-kcal_100g': 374,
          'proteins_100g': 13.5,
          'carbohydrates_100g': 58.7,
          'fat_100g': 7,
        },
      };
      final f = OpenFoodFactsService.parse(data)!;
      expect(f.values[1], 13.5);
      expect(f.stores, 'mercadona');
      expect(FoodLabel.restore(f.name, f.encode()).values, f.values);
      expect(
        OpenFoodFactsService.parse({...data, 'nutriments': {}})!.complete,
        isFalse,
      );
      expect(
        OpenFoodFactsService.parse({...data, 'quantity': '1 l'})!.unit,
        'ml',
      );
    },
  );
  testWidgets('phone recipe uses catalog and saves automatic mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final state = NutriFlowState();
    await tester.pumpWidget(MaterialApp(home: RecipeEditor(state: state)));
    Future<void> tap(String text) async {
      final btn = find.text(text).first;
      await tester.ensureVisible(btn);
      await tester.pumpAndSettle();
      await tester.tap(btn);
      await tester.pumpAndSettle();
    }

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, 'Pollo');
    await tester.enterText(fields.at(2), '2');
    await tap('Buscar alimento o producto');
    await tap('Pechuga de pollo cruda');
    await tester.enterText(fields.at(5), '150');
    await tester.enterText(fields.at(6), 'Cocinar');
    await tester.pumpAndSettle();
    expect(find.textContaining('90 kcal'), findsOneWidget);
    await tap('Guardar receta');
    final saved = decodeRecipe(encodeRecipe(state.allRecipes.first));
    expect(saved.automatic, isTrue);
    expect(estimate(saved.ingredients, 2)!.calories, 90);
    expect(saved.nutritionPerServing.proteinGrams, 17);
  });

  test(
    'Plan previews without writes, rotates meals and preserves other weeks',
    () {
      final state = NutriFlowState(initialDate: DateTime(2026, 12, 25));
      final old = state.weekEntries;
      state.selectDate(DateTime(2027, 1, 1));
      final plan = state.suggestWeek();
      expect(plan.length, 7);
      expect(state.weekEntries, isEmpty);
      for (var j = 1; j < 7; j++) {
        final previous = plan.values.elementAt(j - 1).map((r) => r.id).toSet();
        expect(
          plan.values.elementAt(j).where((r) => previous.contains(r.id)),
          isEmpty,
        );
      }
      state.applyWeek(plan);
      expect(state.weekEntries.length, 28);
      expect(state.buildShoppingItems(fullWeek: true), isNotEmpty);
      state.selectDate(DateTime(2026, 12, 25));
      expect(state.weekEntries, old);
    },
  );
  test('Store photos and source survive shopping check state', () {
    final state = NutriFlowState();
    const f = FoodLabel(
      'Prueba',
      [300, 12, 45, 8],
      code: '12345678',
      stores: 'Lidl',
      image: 'https://images.openfoodfacts.org/example.jpg',
    );
    state.addCustomShoppingItem(
      name: f.name,
      quantityLabel: '2',
      group: f.group,
      product: f,
    );
    final item = state.buildShoppingItems().last;
    state.toggleShoppingItem(item.id);
    expect(state.buildShoppingItems().last.product!.stores, 'Lidl');
  });
}
