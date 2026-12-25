import 'package:flutter_test/flutter_test.dart';
import 'package:nutriflow/app/app_state.dart';
import 'package:nutriflow/app/app.dart';
import 'package:nutriflow/features/recipes/domain/entities/recipe.dart';
import 'package:nutriflow/features/recipes/presentation/pages/recipe_detail_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const p = ProteinPowder('Vainilla', 30, [120, 24, 3, 1]);
  test('scoops scale on both manual and automatic recipes', () {
    final s = NutriFlowState();
    for (final r in [
      s.allRecipes.first,
      s.allRecipes.firstWhere((r) => r.defaultServings > 1),
      s.recipeById('batido_2')!,
    ]) {
      final before = r.nutritionPerServing;
      for (final n in [.5, 1.0, 2.0]) {
        final copy = p.variant(r, n);
        expect(copy.personal, isTrue);
        expect(copy.ingredients.last.quantity, 30 * n * r.defaultServings);
        expect(
          copy.nutritionPerServing.proteinGrams,
          before.proteinGrams + 24 * n,
        );
        expect(copy.nutritionPerServing.calories, before.calories + 120 * n);
        expect(copy.ingredients.length, r.ingredients.length + 1);
        if (r.automatic) {
          expect(
            estimate(copy.ingredients, copy.defaultServings)!.proteinGrams,
            copy.nutritionPerServing.proteinGrams,
          );
        }
      }
    }
  });
  test('suggestions use planned protein, exclude scheduled items and stop at target', () {
    final s = NutriFlowState(initialDate: DateTime(2026, 12, 21));
    s.updateTargets(s.targets.copyWith(proteinGrams: 137));
    expect(s.proteinGap, 25);
    expect(s.suggestions.length, 3);
    final first = s.suggestions.first;
    s.addRecipeToSelectedDate(first);
    expect(s.suggestions.contains(first), false);
    s.updateTargets(s.targets.copyWith(proteinGrams: 110));
    expect(s.suggestions, isEmpty);
  });
  testWidgets('phone goal selection and powder entry', (t) async {
    await t.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final s = NutriFlowState()..navigateTo(AppDestination.nutrition);
    await t.pumpWidget(NutriFlowApp(state: s));
    await t.pumpAndSettle();
    await t.tap(find.text('Mi objetivo'));
    await t.pumpAndSettle();
    await t.tap(find.text('Mantener mi peso'));
    await t.pumpAndSettle();
    expect(s.goal, PersonalGoal.maintain);
    await t.tap(find.text('Mi proteína'));
    await t.pumpAndSettle();
    final fields = find.byType(TextFormField);
    const data = ['Marca', '30', '120', '24', '3', '1,5'];
    for (int i = 0; i < data.length; i++) {
      await t.enterText(fields.at(i), data[i]);
    }
    await t.tap(find.text('Guardar'));
    await t.pumpAndSettle();
    expect(s.powder!.perScoop.last, 1.5);
    expect(t.takeException(), isNull);
  });
  testWidgets('save a half scoop copy without changing the catalog', (t) async {
    final s = NutriFlowState()..setPowder(p);
    await t.pumpWidget(NutriFlowApp(state: s));
    await t.pumpAndSettle();
    final r = s.recipeById('batido_1')!;
    showRecipeDetail(
      t.element(find.byType(Scaffold).first),
      state: s,
      recipe: r,
    );
    await t.pumpAndSettle();
    final button = find.text('Agregar mi proteína');
    await t.scrollUntilVisible(
      button,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
    await t.tap(button);
    await t.pumpAndSettle();
    await t.tap(find.text('½'));
    await t.pumpAndSettle();
    await t.tap(find.text('Guardar copia'));
    await t.pumpAndSettle();
    expect(s.allRecipes.length, 73);
    expect(s.allRecipes.first.ingredients.last.quantity, 15);
    expect(s.recipeById(r.id), same(r));
  });
}
