import '../../domain/entities/recipe.dart';
import '../../domain/repositories/recipe_repository.dart';
import '../datasources/demo_recipes_datasource.dart';

/// In-memory demo implementation of [RecipeRepository].
class MockRecipeRepository implements RecipeRepository {
  MockRecipeRepository() : _recipes = List.of(DemoRecipesDatasource.buildInitialRecipes());

  final List<Recipe> _recipes;

  @override
  List<Recipe> getAllRecipes() => List.unmodifiable(_recipes);

  @override
  Recipe? getById(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  @override
  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);
    if (index == -1) return;
    final current = _recipes[index];
    _recipes[index] = current.copyWith(isFavorite: !current.isFavorite);
  }
}
