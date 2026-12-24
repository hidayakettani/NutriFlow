import '../../../../shared/models/meal_category.dart';

/// Scheduled recipe entry for a specific calendar date and meal slot.
class MealEntry {
  const MealEntry({
    required this.id,
    required this.dateKey,
    required this.category,
    required this.recipeId,
    this.servings = 1,
  });

  final String id;
  final String dateKey;
  final MealCategory category;
  final String recipeId;
  final int servings;

  MealEntry copyWith({int? servings}) {
    return MealEntry(
      id: id,
      dateKey: dateKey,
      category: category,
      recipeId: recipeId,
      servings: servings ?? this.servings,
    );
  }
}

/// Editable local demo nutrition targets (never medical prescriptions).
class NutritionTargets {
  const NutritionTargets({
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
  });

  final int calories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;

  static const NutritionTargets defaultDemo = NutritionTargets(
    calories: 2100,
    proteinGrams: 120,
    carbsGrams: 220,
    fatGrams: 70,
  );

  NutritionTargets copyWith({
    int? calories,
    int? proteinGrams,
    int? carbsGrams,
    int? fatGrams,
  }) {
    return NutritionTargets(
      calories: calories ?? this.calories,
      proteinGrams: proteinGrams ?? this.proteinGrams,
      carbsGrams: carbsGrams ?? this.carbsGrams,
      fatGrams: fatGrams ?? this.fatGrams,
    );
  }
}
