import 'package:nutriflow/features/recipes/presentation/pages/recipe_detail_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutriflow/app/app_state.dart';
import 'package:nutriflow/features/recipes/presentation/pages/recipe_editor.dart';

void main() {
  testWidgets(
    'phone editor validates, accepts a decimal comma and saves without a photo',
    (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final state = NutriFlowState();
      await tester.pumpWidget(MaterialApp(home: RecipeEditor(state: state)));
      final save = find.text('Guardar receta');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(state.allRecipes.length, 72);
      final fields = find.byType(TextFormField);
      for (final e in {
        0: 'Tostada',
        4: 'Pan',
        5: '42,5',
        6: 'Tostá el pan',
        8: '120',
        9: '4',
        10: '22',
        11: '1',
      }.entries) {
        await tester.ensureVisible(fields.at(e.key));
        await tester.enterText(fields.at(e.key), e.value);
      }
      await tester.pumpAndSettle();
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(state.allRecipes.first.title, 'Tostada');
      expect(state.allRecipes.first.ingredients.single.quantity, 42.5);
      expect(state.allRecipes.first.photo, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('detail adds the selected number of portions to the day', (
    tester,
  ) async {
    final state = NutriFlowState();
    final count = state.selectedDayNutrition.calories;
    tester.view.physicalSize = const Size(800, 1250);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: RecipeDetailPage(state: state, recipeId: 'yogur_granola'),
      ),
    );
    final plus = find.byIcon(Icons.add_circle_outline_rounded);
    await tester.ensureVisible(plus);
    await tester.tap(plus);
    await tester.pumpAndSettle();
    final add = find.byIcon(Icons.calendar_today_rounded);
    await tester.ensureVisible(add);
    await tester.tap(add);
    await tester.pump();
    expect(state.selectedDayNutrition.calories, count + 920);
  });
}
