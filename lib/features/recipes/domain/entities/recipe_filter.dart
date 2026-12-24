import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../shared/models/cuisine_type.dart';
import 'recipe.dart';

/// Immutable filter criteria applied to the recipe catalog and dashboard preview.
class RecipeFilter {
  const RecipeFilter({
    this.searchQuery = '',
    this.cuisine,
    this.highProteinOnly = false,
    this.favoritesOnly = false,
    this.maxCalories,
    this.minProtein,
    this.maxPrepMinutes,
    this.ingredientQuery = '',
  });

  final String searchQuery;
  final CuisineType? cuisine;
  final bool highProteinOnly;
  final bool favoritesOnly;
  final int? maxCalories;
  final int? minProtein;
  final int? maxPrepMinutes;
  final String ingredientQuery;

  static const RecipeFilter empty = RecipeFilter();

  bool get hasActiveFilters {
    return searchQuery.trim().isNotEmpty ||
        cuisine != null ||
        highProteinOnly ||
        favoritesOnly ||
        maxCalories != null ||
        minProtein != null ||
        maxPrepMinutes != null ||
        ingredientQuery.trim().isNotEmpty;
  }

  int get activeFilterCount {
    var count = 0;
    if (cuisine != null) count++;
    if (highProteinOnly) count++;
    if (favoritesOnly) count++;
    if (maxCalories != null) count++;
    if (minProtein != null) count++;
    if (maxPrepMinutes != null) count++;
    if (ingredientQuery.trim().isNotEmpty) count++;
    return count;
  }

  RecipeFilter copyWith({
    String? searchQuery,
    CuisineType? cuisine,
    bool clearCuisine = false,
    bool? highProteinOnly,
    bool? favoritesOnly,
    int? maxCalories,
    bool clearMaxCalories = false,
    int? minProtein,
    bool clearMinProtein = false,
    int? maxPrepMinutes,
    bool clearMaxPrepMinutes = false,
    String? ingredientQuery,
  }) {
    return RecipeFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      cuisine: clearCuisine ? null : (cuisine ?? this.cuisine),
      highProteinOnly: highProteinOnly ?? this.highProteinOnly,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
      maxCalories: clearMaxCalories ? null : (maxCalories ?? this.maxCalories),
      minProtein: clearMinProtein ? null : (minProtein ?? this.minProtein),
      maxPrepMinutes:
          clearMaxPrepMinutes ? null : (maxPrepMinutes ?? this.maxPrepMinutes),
      ingredientQuery: ingredientQuery ?? this.ingredientQuery,
    );
  }

  /// Evaluates whether [recipe] satisfies all active filter criteria,
  /// including Argentine/neutral Spanish ingredient synonyms.
  bool matches(Recipe recipe) {
    if (cuisine != null && !recipe.cuisine.matches(cuisine!)) {
      return false;
    }
    if (highProteinOnly && !recipe.isHighProtein) {
      return false;
    }
    if (favoritesOnly && !recipe.isFavorite) {
      return false;
    }
    if (maxCalories != null &&
        recipe.nutritionPerServing.calories > maxCalories!) {
      return false;
    }
    if (minProtein != null &&
        recipe.nutritionPerServing.proteinGrams < minProtein!) {
      return false;
    }
    if (maxPrepMinutes != null && recipe.prepMinutes > maxPrepMinutes!) {
      return false;
    }

    final normalizedIngredient =
        NumberFormatter.normalizeForSearch(ingredientQuery);
    if (normalizedIngredient.isNotEmpty) {
      final ingredientHaystack = recipe.ingredients
          .map((item) => NumberFormatter.normalizeForSearch(item.name))
          .join(' ');
      if (!_matchesWithSynonyms(ingredientHaystack, normalizedIngredient)) {
        return false;
      }
    }

    final normalizedSearch = NumberFormatter.normalizeForSearch(searchQuery);
    if (normalizedSearch.isNotEmpty) {
      final haystack = NumberFormatter.normalizeForSearch(
        '${recipe.title} ${recipe.description} ${recipe.cuisine.label} '
        '${recipe.category.label} '
        '${recipe.ingredients.map((item) => item.name).join(' ')}',
      );
      if (!_matchesWithSynonyms(haystack, normalizedSearch)) {
        return false;
      }
    }

    return true;
  }

  bool _matchesWithSynonyms(String haystack, String normalizedQuery) {
    final terms = _expandSynonyms(normalizedQuery);
    return terms.any(haystack.contains);
  }

  Set<String> _expandSynonyms(String normalizedQuery) {
    final variants = <String>{normalizedQuery};
    for (final group in AppStrings.ingredientSynonyms) {
      final normalizedGroup =
          group.map(NumberFormatter.normalizeForSearch).toSet();
      if (normalizedGroup.any((term) => term == normalizedQuery)) {
        variants.addAll(normalizedGroup);
      }
    }
    return variants;
  }
}
