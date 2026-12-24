import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:nutriflow/app/app.dart';
import 'package:nutriflow/app/app_state.dart';
import 'package:nutriflow/core/constants/app_strings.dart';
import 'package:nutriflow/features/recipes/domain/entities/recipe_filter.dart';
import 'package:nutriflow/shared/models/cuisine_type.dart';

void main() {
  // Monday anchor keeps calendar tests deterministic while still exercising
  // dynamic date computation inside NutriFlowState.
  final mondayAnchor = DateTime(2026, 12, 21);

  group('NutriFlow state & domain logic', () {
    test('Monday demo menu totals match approved visual reference', () {
      final state = NutriFlowState(initialDate: mondayAnchor);
      final totals = state.selectedDayNutrition;

      expect(totals.calories, 1860);
      expect(totals.proteinGrams, 112);
      state.dispose();
    });

    test('Recipe filter supports umbrella Asian cuisine and Spanish synonyms', () {
      final state = NutriFlowState(initialDate: mondayAnchor);

      state.updateRecipeFilter(const RecipeFilter(cuisine: CuisineType.asiatica));
      expect(state.filteredRecipes.length, 5);

      // Synonym: "aguacate" should find "Tostadas con palta y huevo"
      state.updateRecipeFilter(const RecipeFilter(searchQuery: 'aguacate'));
      expect(
        state.filteredRecipes.any((r) => r.id == 'tostadas_palta_huevo'),
        isTrue,
      );

      // Synonym: "fresas" should find "Panqueques de avena con frutillas"
      state.updateRecipeFilter(const RecipeFilter(searchQuery: 'fresas'));
      expect(
        state.filteredRecipes.any((r) => r.id == 'panqueques_avena'),
        isTrue,
      );

      // Numeric nutrition filters
      state.updateRecipeFilter(
        const RecipeFilter(maxCalories: 500, minProtein: 25),
      );
      expect(
        state.filteredRecipes.every(
          (r) =>
              r.nutritionPerServing.calories <= 500 &&
              r.nutritionPerServing.proteinGrams >= 25,
        ),
        isTrue,
      );

      state.dispose();
    });

    test('Serving quantity updates recalculate daily totals and shopping list', () {
      final state = NutriFlowState(initialDate: mondayAnchor);
      final initialCalories = state.selectedDayNutrition.calories;
      final yogurEntry = state.selectedDayEntries
          .firstWhere((entry) => entry.recipeId == 'yogur_granola');

      state.updateMealServings(yogurEntry.id, 2);
      expect(state.selectedDayNutrition.calories, initialCalories + 460);

      final items = state.buildShoppingItems(fullWeek: false);
      final yogurtItem = items.firstWhere((i) => i.name == 'Yogur griego natural');
      expect(yogurtItem.quantityLabel, '400 g');

      state.dispose();
    });

    test('Favorite toggle updates recipe and favorites list', () {
      final state = NutriFlowState(initialDate: mondayAnchor);
      final before = state.recipeById('pad_thai_pollo')!.isFavorite;

      state.toggleFavorite('pad_thai_pollo');
      expect(state.recipeById('pad_thai_pollo')!.isFavorite, !before);

      state.dispose();
    });

    test('Calendar navigation updates selected date and returns to today', () {
      final state = NutriFlowState(initialDate: mondayAnchor);

      state.nextWeek();
      expect(state.selectedDate, DateTime(2026, 12, 28));
      expect(state.isSelectedDateToday, isFalse);

      state.previousWeek();
      expect(state.selectedDate, mondayAnchor);

      state.selectDate(DateTime(2026, 12, 22));
      expect(state.isSelectedDateToday, isFalse);
      state.goToToday();
      expect(state.isSelectedDateToday, isTrue);

      state.dispose();
    });
  });

  group('NutriFlow widget interactions & navigation', () {
    testWidgets('Renders dashboard greeting, Monday totals, and switches tabs', (
      WidgetTester tester,
    ) async {
      final state = NutriFlowState(initialDate: mondayAnchor);
      await tester.binding.setSurfaceSize(const Size(1440, 960));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(NutriFlowApp(state: state));
      await tester.pumpAndSettle();

      expect(find.text('¡Hola, Pau!'), findsOneWidget);
      expect(find.textContaining('1.860 kcal'), findsOneWidget);
      expect(find.textContaining('112 g de proteína'), findsOneWidget);
      expect(find.text('Yogur griego con granola y arándanos'), findsOneWidget);

      // Switch to Recetas tab
      await tester.tap(find.text(AppStrings.navRecipes).first);
      await tester.pumpAndSettle();
      expect(find.text('16 / 16'), findsOneWidget);

      // Switch to Compras tab
      await tester.tap(find.text(AppStrings.navShopping).first);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.shoppingTitle), findsOneWidget);
      expect(find.text(AppStrings.alreadyAtHomeTitle), findsOneWidget);

      // Switch to Despensa tab
      await tester.tap(find.text(AppStrings.navPantry).first);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.pantrySubtitle), findsOneWidget);

      state.dispose();
    });

    testWidgets('Toggles calendar day and updates displayed menu', (
      WidgetTester tester,
    ) async {
      final state = NutriFlowState(initialDate: mondayAnchor);
      await tester.binding.setSurfaceSize(const Size(1440, 960));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(NutriFlowApp(state: state));
      await tester.pumpAndSettle();

      expect(find.text('Menú del lunes'), findsOneWidget);

      await tester.tap(find.text('Mar'));
      await tester.pumpAndSettle();

      expect(find.text('Menú del martes'), findsOneWidget);
      expect(find.text('Milanesa de pollo al horno'), findsOneWidget);

      state.dispose();
    });

    testWidgets('Toggles dark mode cleanly', (WidgetTester tester) async {
      final state = NutriFlowState(initialDate: mondayAnchor);
      await tester.binding.setSurfaceSize(const Size(1440, 960));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(NutriFlowApp(state: state));
      await tester.pumpAndSettle();

      expect(state.isDarkMode, isFalse);
      await tester.tap(find.byTooltip(AppStrings.darkMode));
      await tester.pumpAndSettle();
      expect(state.isDarkMode, isTrue);

      state.dispose();
    });
  });

  group('Responsive layout overflow checks', () {
    for (final width in [360.0, 412.0, 768.0, 1440.0]) {
      testWidgets('No overflow on dashboard, recipes, and shopping at ${width.toInt()}px', (
        WidgetTester tester,
      ) async {
        final state = NutriFlowState(initialDate: mondayAnchor);
        await tester.binding.setSurfaceSize(Size(width, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(NutriFlowApp(state: state));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        state.navigateTo(AppDestination.recipes);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        state.navigateTo(AppDestination.shopping);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        state.navigateTo(AppDestination.pantry);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        state.dispose();
      });
    }
  });
}
