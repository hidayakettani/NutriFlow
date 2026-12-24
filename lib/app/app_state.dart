import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/number_formatter.dart';
import '../features/meal_planner/data/repositories/mock_meal_planner_repository.dart';
import '../features/meal_planner/domain/entities/meal_entry.dart';
import '../features/meal_planner/domain/repositories/meal_planner_repository.dart';
import '../features/recipes/data/repositories/mock_recipe_repository.dart';
import '../features/recipes/domain/entities/recipe.dart';
import '../features/recipes/domain/entities/recipe_filter.dart';
import '../features/recipes/domain/repositories/recipe_repository.dart';
import '../features/shopping_list/data/repositories/mock_shopping_list_repository.dart';
import '../features/shopping_list/domain/entities/shopping_item.dart';
import '../features/shopping_list/domain/repositories/shopping_list_repository.dart';
import '../shared/models/meal_category.dart';

/// All navigable destinations across primary bar and user profile menu.
enum AppDestination {
  week,
  recipes,
  shopping,
  pantry,
  nutrition,
  batchCooking,
  history,
  favorites,
  settings,
}

/// Top-level in-memory application state controller coordinating repositories.
///
/// Uses mock/demo repositories only; no cloud sync or permanent storage occurs
/// in this frontend phase.
class NutriFlowState extends ChangeNotifier {
  NutriFlowState({
    RecipeRepository? recipeRepository,
    MealPlannerRepository? mealPlannerRepository,
    ShoppingListRepository? shoppingListRepository,
    DateTime? initialDate,
  })  : _today = DateFormatter.dateOnly(initialDate ?? DateTime.now()),
        _selectedDate = DateFormatter.dateOnly(initialDate ?? DateTime.now()),
        _recipeRepo = recipeRepository ?? MockRecipeRepository(),
        _plannerRepo = mealPlannerRepository ??
            MockMealPlannerRepository(anchorDate: initialDate ?? DateTime.now()),
        _shoppingRepo = shoppingListRepository ?? MockShoppingListRepository();

  final RecipeRepository _recipeRepo;
  final MealPlannerRepository _plannerRepo;
  final ShoppingListRepository _shoppingRepo;

  final DateTime _today;
  DateTime _selectedDate;
  AppDestination _destination = AppDestination.week;
  ThemeMode _themeMode = ThemeMode.light;
  String _profileName = AppConstants.defaultProfileName;
  NutritionTargets _targets = NutritionTargets.defaultDemo;
  RecipeFilter _recipeFilter = RecipeFilter.empty;
  RecipeFilter _dashboardFilter = RecipeFilter.empty;
  bool _shoppingFullWeek = false;
  int _customItemCounter = 0;
  int _customMealCounter = 0;

  DateTime get today => _today;
  DateTime get selectedDate => _selectedDate;
  String get selectedDateKey => DateFormatter.toDateKey(_selectedDate);
  List<DateTime> get currentWeekDays => DateFormatter.weekDays(_selectedDate);
  bool get isSelectedDateToday => DateFormatter.isSameDay(_selectedDate, _today);
  bool get isViewingCurrentWeek => DateFormatter.isSameDay(
        DateFormatter.startOfWeek(_selectedDate),
        DateFormatter.startOfWeek(_today),
      );

  AppDestination get destination => _destination;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  String get profileName => _profileName;
  String get profileInitial =>
      _profileName.trim().isEmpty ? 'P' : _profileName.trim()[0].toUpperCase();
  NutritionTargets get targets => _targets;
  RecipeFilter get recipeFilter => _recipeFilter;
  RecipeFilter get dashboardFilter => _dashboardFilter;
  bool get shoppingFullWeek => _shoppingFullWeek;

  // Navigation
  void navigateTo(AppDestination destination) {
    if (_destination == destination) return;
    _destination = destination;
    notifyListeners();
  }

  // Theme & Profile
  void toggleThemeMode() {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void updateProfileName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _profileName = trimmed;
    notifyListeners();
  }

  void updateTargets(NutritionTargets updated) {
    _targets = updated;
    notifyListeners();
  }

  // Calendar
  void selectDate(DateTime date) {
    final normalized = DateFormatter.dateOnly(date);
    if (DateFormatter.isSameDay(normalized, _selectedDate)) return;
    _selectedDate = normalized;
    notifyListeners();
  }

  void previousWeek() {
    _selectedDate = _selectedDate.subtract(const Duration(days: 7));
    notifyListeners();
  }

  void nextWeek() {
    _selectedDate = _selectedDate.add(const Duration(days: 7));
    notifyListeners();
  }

  void goToToday() {
    _selectedDate = _today;
    notifyListeners();
  }

  // Recipes & favorites
  List<Recipe> get allRecipes => _recipeRepo.getAllRecipes();

  Recipe? recipeById(String id) => _recipeRepo.getById(id);

  List<Recipe> get favoriteRecipes =>
      allRecipes.where((recipe) => recipe.isFavorite).toList(growable: false);

  List<Recipe> get filteredRecipes =>
      allRecipes.where(_recipeFilter.matches).toList(growable: false);

  void updateRecipeFilter(RecipeFilter filter) {
    _recipeFilter = filter;
    notifyListeners();
  }

  void clearRecipeFilters() {
    _recipeFilter = RecipeFilter.empty;
    notifyListeners();
  }

  void updateDashboardFilter(RecipeFilter filter) {
    _dashboardFilter = filter;
    notifyListeners();
  }

  void clearDashboardFilters() {
    _dashboardFilter = RecipeFilter.empty;
    notifyListeners();
  }

  void toggleFavorite(String recipeId) {
    _recipeRepo.toggleFavorite(recipeId);
    notifyListeners();
  }

  // Meal planning
  List<MealEntry> get selectedDayEntries {
    final entries = _plannerRepo.getEntriesForDate(selectedDateKey);
    entries.sort((a, b) => a.category.index.compareTo(b.category.index));
    return entries;
  }

  /// Entries for the selected day after applying dashboard filter pills.
  List<MealEntry> get visibleSelectedDayEntries {
    if (!_dashboardFilter.hasActiveFilters) return selectedDayEntries;
    return selectedDayEntries.where((entry) {
      final recipe = _recipeRepo.getById(entry.recipeId);
      return recipe != null && _dashboardFilter.matches(recipe);
    }).toList(growable: false);
  }

  /// Calculates total nutrition across all meals scheduled on [date].
  NutritionInfo nutritionForDate(DateTime date) {
    final dateKey = DateFormatter.toDateKey(date);
    final entries = _plannerRepo.getEntriesForDate(dateKey);
    var total = NutritionInfo.zero;
    for (final entry in entries) {
      final recipe = _recipeRepo.getById(entry.recipeId);
      if (recipe == null) continue;
      total = total + recipe.nutritionPerServing.scale(entry.servings);
    }
    return total;
  }

  /// Dynamically summed nutrition totals for the currently selected day.
  NutritionInfo get selectedDayNutrition => nutritionForDate(_selectedDate);

  void updateMealServings(String entryId, int servings) {
    _plannerRepo.updateServings(entryId, servings);
    notifyListeners();
  }

  void removeMealEntry(String entryId) {
    _plannerRepo.removeEntry(entryId);
    notifyListeners();
  }

  void addRecipeToSelectedDate(Recipe recipe, {MealCategory? category}) {
    _customMealCounter++;
    final entry = MealEntry(
      id: 'custom_meal_$_customMealCounter',
      dateKey: selectedDateKey,
      category: category ?? recipe.category,
      recipeId: recipe.id,
      servings: 1,
    );
    _plannerRepo.addEntry(entry);
    notifyListeners();
  }

  // Shopping list
  void setShoppingScope({required bool fullWeek}) {
    if (_shoppingFullWeek == fullWeek) return;
    _shoppingFullWeek = fullWeek;
    notifyListeners();
  }

  /// Returns aggregated shopping items for either the selected day or whole week.
  List<ShoppingItem> buildShoppingItems({bool? fullWeek}) {
    final useWeek = fullWeek ?? _shoppingFullWeek;
    final checkedIds = _shoppingRepo.getCheckedIds();
    final targetDateKeys = useWeek
        ? currentWeekDays.map(DateFormatter.toDateKey).toSet()
        : {selectedDateKey};

    final aggregated = <String, _AggregatedIngredient>{};
    for (final entry in _plannerRepo.getAllEntries()) {
      if (!targetDateKeys.contains(entry.dateKey)) continue;
      final recipe = _recipeRepo.getById(entry.recipeId);
      if (recipe == null) continue;
      final factor = entry.servings / recipe.defaultServings;

      for (final ingredient in recipe.ingredients) {
        final key =
            '${NumberFormatter.normalizeForSearch(ingredient.name)}|${ingredient.unit}';
        final existing = aggregated[key];
        final addQty = ingredient.quantity * factor;
        if (existing == null) {
          aggregated[key] = _AggregatedIngredient(
            id: 'ing_$key',
            name: ingredient.name,
            quantity: addQty,
            unit: ingredient.unit,
            group: ingredient.group,
            inPantry: ingredient.inPantryByDefault,
          );
        } else {
          existing.quantity += addQty;
          existing.inPantry = existing.inPantry || ingredient.inPantryByDefault;
        }
      }
    }

    final items = aggregated.values.map((agg) {
      final qtyLabel = agg.unit == 'u'
          ? NumberFormatter.formatQuantity(agg.quantity)
          : '${NumberFormatter.formatQuantity(agg.quantity)} ${agg.unit}';
      return ShoppingItem(
        id: agg.id,
        name: agg.name,
        quantityLabel: qtyLabel,
        group: agg.group,
        checked: checkedIds.contains(agg.id),
        inPantry: agg.inPantry,
      );
    }).toList();

    for (final custom in _shoppingRepo.getCustomItems()) {
      items.add(custom.copyWith(checked: checkedIds.contains(custom.id)));
    }

    return items;
  }

  void toggleShoppingItem(String itemId) {
    _shoppingRepo.toggleChecked(itemId);
    notifyListeners();
  }

  void addCustomShoppingItem({
    required String name,
    required String quantityLabel,
    required IngredientGroup group,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _customItemCounter++;
    _shoppingRepo.addCustomItem(
      ShoppingItem(
        id: 'custom_item_$_customItemCounter',
        name: trimmed,
        quantityLabel: quantityLabel.trim().isEmpty ? '1' : quantityLabel.trim(),
        group: group,
        isCustom: true,
      ),
    );
    notifyListeners();
  }
}

class _AggregatedIngredient {
  _AggregatedIngredient({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.group,
    required this.inPantry,
  });

  final String id;
  final String name;
  double quantity;
  final String unit;
  final IngredientGroup group;
  bool inPantry;
}
