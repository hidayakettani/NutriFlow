import 'dart:typed_data';

import '../../../../shared/models/cuisine_type.dart';
import '../../../../shared/models/meal_category.dart';

/// Broad grocery aisle categories for shopping list grouping.
enum IngredientGroup {
  proteinas('Proteínas'),
  frutasYVerduras('Frutas y verduras'),
  lacteos('Lácteos y huevos'),
  almacen('Almacén y especias');

  const IngredientGroup(this.label);

  /// User-facing Spanish group title.
  final String label;
}

/// Illustrative nutritional profile for a single serving of a recipe.
class NutritionInfo {
  const NutritionInfo({
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
  });

  final int calories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;

  /// Scales nutritional values proportionally by [servings].
  NutritionInfo scale(int servings) {
    return NutritionInfo(
      calories: calories * servings,
      proteinGrams: proteinGrams * servings,
      carbsGrams: carbsGrams * servings,
      fatGrams: fatGrams * servings,
    );
  }

  /// Combines two nutritional totals.
  NutritionInfo operator +(NutritionInfo other) {
    return NutritionInfo(
      calories: calories + other.calories,
      proteinGrams: proteinGrams + other.proteinGrams,
      carbsGrams: carbsGrams + other.carbsGrams,
      fatGrams: fatGrams + other.fatGrams,
    );
  }

  static const NutritionInfo zero = NutritionInfo(
    calories: 0,
    proteinGrams: 0,
    carbsGrams: 0,
    fatGrams: 0,
  );
}

/// Single ingredient entry belonging to a recipe.
class RecipeIngredient {
  const RecipeIngredient({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.group,
    this.inPantryByDefault = false,
  });

  final String name;
  final double quantity;
  final String unit;
  final IngredientGroup group;

  /// Indicates whether the demo pantry marks this ingredient as already at home.
  final bool inPantryByDefault;

  /// Scales ingredient quantity proportionally from base servings to target servings.
  RecipeIngredient scaled(double factor) {
    return RecipeIngredient(
      name: name,
      quantity: quantity * factor,
      unit: unit,
      group: group,
      inPantryByDefault: inPantryByDefault,
    );
  }
}

/// Core recipe entity used across planner, catalog, and detail screens.
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.imageAsset,
    required this.category,
    required this.cuisine,
    required this.prepMinutes,
    required this.defaultServings,
    required this.nutritionPerServing,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
    this.photo,
    this.notes = "",
  });

  final String id;
  final String title;
  final String description;
  final String imageAsset;
  final MealCategory category;
  final CuisineType cuisine;
  final int prepMinutes;
  final int defaultServings;
  final NutritionInfo nutritionPerServing;
  final List<RecipeIngredient> ingredients;
  final List<String> steps;
  final bool isFavorite;
  final Uint8List? photo;
  final String notes;
  bool get personal => id.startsWith('local_');

  /// Convenience threshold for the "Alta en proteína" filter (>= 25 g/serving).
  bool get isHighProtein => nutritionPerServing.proteinGrams >= 25;

  Recipe copyWith({bool? isFavorite}) {
    return Recipe(
      id: id,
      photo: photo,
      notes: notes,
      title: title,
      description: description,
      imageAsset: imageAsset,
      category: category,
      cuisine: cuisine,
      prepMinutes: prepMinutes,
      defaultServings: defaultServings,
      nutritionPerServing: nutritionPerServing,
      ingredients: ingredients,
      steps: steps,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
