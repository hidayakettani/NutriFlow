part of 'app_state.dart';

extension Notebook on NutriFlowState {
  List<Map<String, dynamic>> get plans => List.unmodifiable(_plans);
  List<Map<String, dynamic>> reviews(String id) =>
      _reviews.where((e) => e['recipe'] == id).toList();
  void review(String id, int stars, String memo) {
    _reviews.insert(0, {
      'recipe': id,
      'stars': stars,
      'memo': memo.trim(),
      'date': DateFormatter.toDateKey(DateTime.now()),
    });
    _changed();
  }

  void saveCollection(
    String name,
    List<Map<String, dynamic>> dishes, {
    String memo = '',
  }) {
    _plans.insert(0, {
      'title': name.trim(),
      'memo': memo.trim(),
      'dishes': dishes,
      'date': DateFormatter.toDateKey(DateTime.now()),
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
    });
    _changed();
  }

  bool isPacked(String key) => _packed.contains(key);
  void markPacked(String key, bool done) {
    if (done) {
      _packed.add(key);
    } else {
      _packed.remove(key);
    }
    _changed();
  }

  List<Recipe> searchRecipes(Iterable<Recipe> source, RecipeFilter filter) {
    var q = NumberFormatter.normalizeForSearch(filter.searchQuery);
    int? extract(String pattern) {
      final m = RegExp(pattern).firstMatch(q);
      if (m == null) return null;
      q = q.replaceFirst(m[0]!, ' ');
      return int.tryParse(m[1]!);
    }

    final max = extract(r'(?:menos de|<)\s*(\d+)\s*(?:kcal|calorias|cal|k)\b');
    final min = extract(
      r'(?:al menos|minimo de)\s*(\d+)\s*g(?:ramos)?(?: de)? proteinas?',
    );
    final time = extract(r'(?:en|hasta)\s*(\d+)\s*min(?:utos?)?\b');
    final count = extract(
      r'\b(\d+)\s+(?=recetas?|desayunos?|almuerzos?|cenas?|meriendas?)',
    );
    bool take(String pattern) {
      final re = RegExp(pattern);
      if (!re.hasMatch(q)) return false;
      q = q.replaceAll(re, ' ');
      return true;
    }

    final rated = take(r'\bmejor valorad[oa]s?\b');
    final favorites = take(r'\bfavorit[oa]s?\b');
    final protein = take(r'\balt[oa]s? en proteinas?\b');
    final noOven = take(r'\bsin horno\b');
    final quick = take(r'\brapid[oa]s?\b');
    MealCategory? category;
    for (final c in MealCategory.values) {
      if (take('\\b${c.name}s?\\b')) category = c;
    }
    final terms = q
        .replaceAll(
          RegExp(
            r'\b(quiero|dame|busco|recetas?|con|para|que|sean|y|de|las|los|del|un|una|por|favor)\b|[,?.!]',
          ),
          ' ',
        )
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final basic = filter.copyWith(searchQuery: '');
    final results = source
        .where(
          (r) =>
              basic.matches(r) &&
              (category == null || r.category == category) &&
              (!favorites || r.isFavorite) &&
              (!protein || r.isHighProtein) &&
              (!quick || r.prepMinutes <= 20) &&
              (!noOven ||
                  !RegExp(r'\bhorno\b|horne')
                      .hasMatch(r.steps.join(' ').toLowerCase())) &&
              (max == null ||
                  (r.nutritionPerServing.calories > 0 &&
                      r.nutritionPerServing.calories < max)) &&
              (min == null || r.nutritionPerServing.proteinGrams >= min) &&
              (time == null || r.prepMinutes <= time) &&
              terms.every((word) => RecipeFilter(searchQuery: word).matches(r)),
        )
        .toList();
    double score(Recipe r) {
      final values = reviews(r.id)
          .map((e) => e['stars'] as int)
          .where((n) => n > 0)
          .toList();
      return values.isEmpty
          ? 0
          : values.reduce((a, b) => a + b) / values.length;
    }

    if (rated) {
      results.removeWhere((r) => score(r) == 0);
      results.sort((a, b) => score(b).compareTo(score(a)));
    }
    return (count == null ? results : results.take(count)).toList();
  }
}
