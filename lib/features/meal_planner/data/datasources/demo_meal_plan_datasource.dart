import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/models/meal_category.dart';
import '../../domain/entities/meal_entry.dart';

/// Builds a realistic demo weekly plan anchored dynamically to the current week
/// (Monday–Sunday) with no hardcoded calendar dates.
abstract final class DemoMealPlanDatasource {
  static List<MealEntry> buildCurrentWeekPlan(DateTime anchorDate) {
    final days = DateFormatter.weekDays(anchorDate);
    final entries = <MealEntry>[];

    void add(int dayIndex, MealCategory category, String recipeId, {int servings = 1}) {
      final dateKey = DateFormatter.toDateKey(days[dayIndex]);
      entries.add(
        MealEntry(
          id: '${dateKey}_${category.name}_$recipeId',
          dateKey: dateKey,
          category: category,
          recipeId: recipeId,
          servings: servings,
        ),
      );
    }

    // Monday — mirrors the approved visual reference (1.860 kcal · 112 g protein)
    add(0, MealCategory.desayuno, 'yogur_granola');
    add(0, MealCategory.almuerzo, 'salmon_teriyaki');
    add(0, MealCategory.cena, 'pad_thai_pollo');

    // Tuesday
    add(1, MealCategory.desayuno, 'tostadas_palta_huevo');
    add(1, MealCategory.almuerzo, 'milanesa_pollo');
    add(1, MealCategory.merienda, 'panqueques_avena');
    add(1, MealCategory.cena, 'pollo_chimichurri');

    // Wednesday
    add(2, MealCategory.desayuno, 'avena_banana_canela');
    add(2, MealCategory.almuerzo, 'bibimbap');
    add(2, MealCategory.cena, 'ramen_pollo');

    // Thursday
    add(3, MealCategory.desayuno, 'yogur_granola');
    add(3, MealCategory.almuerzo, 'bowl_tofu_edamame');
    add(3, MealCategory.merienda, 'ensalada_mediterranea');
    add(3, MealCategory.cena, 'tortilla_espanola');

    // Friday
    add(4, MealCategory.desayuno, 'tostadas_palta_huevo');
    add(4, MealCategory.almuerzo, 'empanadas_carne');
    add(4, MealCategory.cena, 'salmon_teriyaki');

    // Saturday
    add(5, MealCategory.desayuno, 'panqueques_avena');
    add(5, MealCategory.almuerzo, 'gazpacho_andaluz');
    add(5, MealCategory.cena, 'pastel_papa');

    // Sunday
    add(6, MealCategory.desayuno, 'avena_banana_canela');
    add(6, MealCategory.almuerzo, 'pollo_chimichurri');
    add(6, MealCategory.cena, 'pad_thai_pollo');

    return entries;
  }
}
