import '../entities/recipe.dart';

/// Abstraction over recipe storage so demo sources can later be replaced
/// by a local database or cloud backend without altering presentation code.
abstract interface class RecipeRepository {
  List<Recipe> getAllRecipes();
  Recipe? getById(String id);
  void upsert(Recipe recipe);
  void delete(String id);
  void toggleFavorite(String id);
}
