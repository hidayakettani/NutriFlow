import 'dart:convert';

import '../../../shared/models/cuisine_type.dart';
import '../../../shared/models/meal_category.dart';
import '../domain/entities/recipe.dart';

/// Ingredient quantities apply to the entire batch. Macros are per portion.
Map<String, Object?> encodeRecipe(Recipe r) => {
  'id': r.id,
  'auto': r.automatic,
  'title': r.title,
  'description': r.description,
  'notes': r.notes,
  'asset': r.imageAsset,
  if (r.photo != null) 'photo': base64Encode(r.photo!),
  'category': r.category.name,
  'cuisine': r.cuisine.name,
  'minutes': r.prepMinutes,
  'servings': r.defaultServings,
  'steps': r.steps,
  'calories': r.nutritionPerServing.calories,
  'protein': r.nutritionPerServing.proteinGrams,
  'carbs': r.nutritionPerServing.carbsGrams,
  'fat': r.nutritionPerServing.fatGrams,
  'ingredients': [
    for (final i in r.ingredients)
      {
        'name': i.name,
        if (i.food != null) 'food': i.food!.encode(),
        'quantity': i.quantity,
        'unit': i.unit,
        'group': i.group.name,
      },
  ],
};

Recipe decodeRecipe(Map<String, dynamic> m) => Recipe(
  id: m['id'],
  automatic: m['auto'] ?? false,
  title: m['title'],
  description: m['description'],
  notes: m['notes'],
  imageAsset: m['asset'],
  photo: m['photo'] == null ? null : base64Decode(m['photo']),
  category: MealCategory.values.byName(m['category']),
  cuisine: CuisineType.values.byName(m['cuisine']),
  prepMinutes: m['minutes'],
  defaultServings: m['servings'],
  nutritionPerServing: NutritionInfo(
    calories: m['calories'],
    proteinGrams: m['protein'],
    carbsGrams: m['carbs'],
    fatGrams: m['fat'],
  ),
  steps: List<String>.from(m['steps']),
  ingredients: [
    for (final i in m['ingredients'])
      RecipeIngredient(
        name: i['name'],
        food: i['food'] == null
            ? null
            : FoodLabel.restore(i['name'], i['food']),
        quantity: (i['quantity'] as num).toDouble(),
        unit: i['unit'],
        group: IngredientGroup.values.byName(i['group']),
      ),
  ],
);
