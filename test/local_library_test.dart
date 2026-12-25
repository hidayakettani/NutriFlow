import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_io.dart';
import 'package:nutriflow/app/app_state.dart';
import 'package:nutriflow/features/recipes/domain/entities/recipe.dart';
import 'package:nutriflow/shared/models/cuisine_type.dart';
import 'package:nutriflow/shared/models/meal_category.dart';

Recipe sample({String name = 'Pan casero', Uint8List? bytes}) => Recipe(
  id: 'local_test',
  title: name,
  photo: bytes,
  description: 'Pan',
  notes: 'Dejar enfriar',
  category: MealCategory.desayuno,
  cuisine: CuisineType.argentina,
  imageAsset: '',
  prepMinutes: 25,
  defaultServings: 4,
  nutritionPerServing: const NutritionInfo(
    calories: 150,
    proteinGrams: 6,
    carbsGrams: 25,
    fatGrams: 3,
  ),
  ingredients: const [
    RecipeIngredient(
      name: 'Harina',
      quantity: 200,
      unit: 'g',
      group: IngredientGroup.almacen,
    ),
  ],
  steps: const ['Mezclá', 'Horneá'],
);

void main() {
  late Directory folder;
  late Database db;
  final monday = DateTime(2026, 12, 21);
  Future<NutriFlowState> open() async {
    db = await databaseFactoryIo.openDatabase('${folder.path}/library.db');
    return LocalLibrary(db).load(today: monday);
  }

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('cookbook');
  });
  tearDown(() async {
    await db.close();
    await folder.delete(recursive: true);
  });

  test('reopen on disk preserves photos, portions, profile, favorites and shopping', () async {
    final s = await open();
    final bytes = Uint8List.fromList([0, 5, 120, 255]);
    final r = sample(bytes: bytes);
    s.setGoal(PersonalGoal.balanced);
    s.setPowder(ProteinPowder('Marca', 30, [120, 24, 3, 1], photo: bytes));
    final before = s.selectedDayNutrition.calories;
    expect(await s.saveRecipe(r), isTrue);
    s.toggleFavorite(r.id);
    s.addRecipeToSelectedDate(r, servings: 2);
    s.toggleThemeMode();
    s.updateProfileName('Sol');
    s.setStock(const PantryStock('Tomate', 350, 'g'));
    s.updateTargets(s.targets.copyWith(proteinGrams: 99));
    s.addCustomShoppingItem(
      name: 'Té',
      quantityLabel: '1',
      group: IngredientGroup.almacen,
    );
    s.toggleShoppingItem(s.buildShoppingItems().last.id);
    await s.flushed;
    await db.close();
    final restored = await open();
    final copy = restored.recipeById(r.id)!;
    expect(restored.goal, PersonalGoal.balanced);
    expect(restored.powder!.photo, orderedEquals(bytes));
    expect(restored.powder!.perScoop[1], 24);
    expect(copy.photo, orderedEquals(bytes));
    expect(copy.notes, r.notes);
    expect(copy.isFavorite, isTrue);
    expect(restored.selectedDayNutrition.calories, before + 300);
    expect(
      restored
          .buildShoppingItems()
          .firstWhere((i) => i.name == 'Harina')
          .quantityLabel,
      '100 g',
    );
    expect(restored.buildShoppingItems().last.checked, isTrue);
    expect(restored.profileName, 'Sol');
    expect(restored.stock.single.quantity, 350);
    expect(restored.targets.proteinGrams, 99);
    expect(restored.isDarkMode, isTrue);
  });

  test(
    'edit, remove photo and delete only personal recipes with linked meals',
    () async {
      var s = await open();
      await s.saveRecipe(sample(bytes: Uint8List(20)));
      s.addRecipeToSelectedDate(sample());
      await s.saveRecipe(sample(name: 'Pan nuevo'));
      await db.close();
      s = await open();
      expect(s.allRecipes.first.title, 'Pan nuevo');
      expect(s.allRecipes.first.photo, isNull);
      expect(await s.deleteRecipe('yogur_granola'), isFalse);
      expect(await s.deleteRecipe('local_test'), isTrue);
      await db.close();
      s = await open();
      expect(s.recipeById('local_test'), isNull);
      expect(
        s.selectedDayEntries.any((e) => e.recipeId == 'local_test'),
        isFalse,
      );
      expect(s.allRecipes.length, 72);
    },
  );

  test('a second stale window cannot overwrite a newer save', () async {
    final first = await open();
    final second = await LocalLibrary(db).load(today: monday);
    expect(await first.saveRecipe(sample()), isTrue);
    expect(await second.saveRecipe(sample(name: 'Otra')), isFalse);
    expect(second.storageError, isNotNull);
    expect(
      (await LocalLibrary(db).load()).recipeById('local_test')!.title,
      'Pan casero',
    );
  });
}
