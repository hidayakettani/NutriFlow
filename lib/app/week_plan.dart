part of 'app_state.dart';

extension WeekPlan on NutriFlowState {
  List<MealEntry> get weekEntries => [
    for (final day in currentWeekDays)
      ..._plannerRepo.getEntriesForDate(DateFormatter.toDateKey(day)),
  ];

  /// Compare bounded combinations, avoiding consecutive repeats when possible.
  Map<DateTime, List<Recipe>> suggestWeek() {
    final result = <DateTime, List<Recipe>>{};
    final counts = <String, int>{};
    final recent = <String, int>{};
    final start = currentWeekDays.first;
    final end = currentWeekDays.last;
    for (final e in _plannerRepo.getAllEntries()) {
      final date = DateTime.tryParse(e.dateKey);
      if (date == null || (!date.isBefore(start) && !date.isAfter(end))) {
        continue;
      }
      final distance = date.isBefore(start)
          ? start.difference(date)
          : date.difference(end);
      if (distance.inDays < 60) {
        recent.update(e.recipeId, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    double penalty(Recipe r) =>
        (counts[r.id] ?? 0) * .24 +
        (recent[r.id] ?? 0) * .03 -
        (r.cuisine == CuisineType.argentina ||
                r.cuisine.matches(CuisineType.asiatica)
            ? 0.055
            : 0) -
        (r.isFavorite ? 0.025 : 0);
    final available = allRecipes;
    for (final day in currentWeekDays) {
      var options = <List<Recipe>>[[]];
      for (final slot in MealCategory.values) {
        final pool = available.where((r) => r.category == slot).toList();
        if (pool.isEmpty) continue;
        if (pool.length > 1 && result.isNotEmpty) {
          pool.removeWhere((r) => result.values.last.contains(r));
        }
        pool.sort((a, b) => penalty(a).compareTo(penalty(b)));
        options = [
          for (final base in options)
            for (final r in pool.take(6)) [...base, r],
        ];
      }
      double best = double.infinity;
      for (final option in options) {
        final n = totalFor(option);
        final cost =
            (n.calories - targets.calories).abs() /
                targets.calories.clamp(1, 99999) +
            (n.proteinGrams - targets.proteinGrams).abs() /
                targets.proteinGrams.clamp(1, 99999) +
            option.fold<double>(0, (v, r) => v + penalty(r));
        if (cost < best) {
          result[day] = option;
          best = cost;
        }
      }
      for (final r in result[day]!) {
        counts.update(r.id, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    return result;
  }

  NutritionInfo totalFor(List<Recipe> menu) =>
      menu.fold(NutritionInfo.zero, (n, r) => n + r.nutritionPerServing);
  void applyWeek(Map<DateTime, List<Recipe>> plan) {
    if (!currentWeekDays.every((d) => plan[d]?.isNotEmpty == true)) return;
    for (final e in weekEntries) {
      _plannerRepo.removeEntry(e.id);
    }
    for (final day in currentWeekDays) {
      for (final r in plan[day]!) {
        _plannerRepo.addEntry(
          MealEntry(
            id: 'custom_meal_${++_customMealCounter}',
            dateKey: DateFormatter.toDateKey(day),
            category: r.category,
            recipeId: r.id,
          ),
        );
      }
    }
    _changed();
  }
}
