part of 'app_state.dart';

enum PersonalGoal {
  maintain('Mantener mi peso'),
  muscle('Ganar masa muscular'),
  lose('Perder peso'),
  balanced('Comer equilibradamente');

  const PersonalGoal(this.label);
  final String label;
}

class ProteinPowder {
  const ProteinPowder(this.brand, this.grams, this.perScoop, {this.photo});
  final String brand;
  final double grams;
  final List<double> perScoop;
  final Uint8List? photo;

  RecipeIngredient ingredient(double scoops) {
    final name = 'Proteína en polvo · $brand';
    return RecipeIngredient(
      name: name,
      quantity: grams * scoops,
      unit: 'g',
      group: IngredientGroup.proteinas,
      food: FoodLabel(name, [
        for (final n in perScoop) n * 100 / grams,
      ], group: IngredientGroup.proteinas),
    );
  }

  Recipe variant(Recipe source, double scoops) {
    final added = ingredient(scoops * source.defaultServings);
    final rows = [...source.ingredients, added];
    final total =
        source.nutritionPerServing + estimate([added], source.defaultServings)!;
    return Recipe(
      id: 'local_${DateTime.now().microsecondsSinceEpoch}',
      title: '${source.title} + $brand',
      category: source.category,
      cuisine: source.cuisine,
      description: source.description,
      imageAsset: source.imageAsset,
      photo: source.photo,
      notes: source.notes,
      prepMinutes: source.prepMinutes,
      defaultServings: source.defaultServings,
      ingredients: rows,
      steps: [
        ...source.steps,
        'Incorporá la proteína según las instrucciones del envase.',
      ],
      automatic: source.automatic,
      nutritionPerServing: source.automatic
          ? estimate(rows, source.defaultServings) ?? total
          : total,
    );
  }
}

extension NutritionTools on NutriFlowState {
  ProteinPowder? get powder => _powder;
  PersonalGoal? get goal => _goal;
  void setGoal(PersonalGoal? value) {
    _goal = value;
    _changed();
  }

  void setPowder(ProteinPowder? value) {
    _powder = value;
    _changed();
  }

  int get proteinGap =>
      (targets.proteinGrams - selectedDayNutrition.proteinGrams).clamp(
        0,
        targets.proteinGrams,
      );
  int pantryMatches(Recipe r) => r.ingredients
      .where((i) => covers(i.scaled(1 / r.defaultServings)))
      .length;
  List<Recipe> get suggestions {
    final gap = proteinGap;
    if (gap == 0) return [];
    final planned = selectedDayEntries.map((e) => e.recipeId).toSet();
    final candidates = allRecipes
        .where(
          (r) =>
              !planned.contains(r.id) &&
              r.nutritionPerServing.proteinGrams > 0 &&
              r.ingredients.isNotEmpty,
        )
        .toList();
    double score(Recipe r) =>
        (r.nutritionPerServing.proteinGrams - gap).abs() -
        5 * pantryMatches(r) / r.ingredients.length;
    candidates.sort((a, b) => score(a).compareTo(score(b)));
    return candidates.take(3).toList();
  }
}
