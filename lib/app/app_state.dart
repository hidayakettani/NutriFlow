import '../core/services/cloud.dart';

import 'dart:typed_data';
import 'dart:convert';

import '../shared/models/cuisine_type.dart';

import 'package:sembast/sembast.dart';

import '../features/recipes/data/recipe_codec.dart';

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

part 'local_library.dart';
part 'week_plan.dart';
part 'pantry.dart';
part 'protein.dart';
part 'sync.dart';
part 'notebook.dart';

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

/// Coordinates the working copy and ordered local saves.
class NutriFlowState extends ChangeNotifier {
  NutriFlowState({
    RecipeRepository? recipeRepository,
    MealPlannerRepository? mealPlannerRepository,
    ShoppingListRepository? shoppingListRepository,
    DateTime? initialDate,
    this.library,
  }) : _today = DateFormatter.dateOnly(initialDate ?? DateTime.now()),
       _selectedDate = DateFormatter.dateOnly(initialDate ?? DateTime.now()),
       _recipeRepo = recipeRepository ?? MockRecipeRepository(),
       _plannerRepo =
           mealPlannerRepository ??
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
  bool get isSelectedDateToday =>
      DateFormatter.isSameDay(_selectedDate, _today);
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

  final LocalLibrary? library;
  final _dirtyRecipes = <String>{};
  Future<void> _pending = Future.value();
  Future<void> get flushed => _pending;
  String? storageError;
  String? syncWarning;
  bool _closed = false;
  final _reviews = <Map<String, dynamic>>[];
  final _plans = <Map<String, dynamic>>[];
  final _packed = <String>{};
  bool mineOnly = false;
  ProteinPowder? _powder;
  PersonalGoal? _goal;

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }

  void _changed() {
    notifyListeners();
    final local = library;
    if (local == null) return;
    _pending = _pending.then((_) async {
      final previous = storageError;
      try {
        await local.write(this);
        storageError = null;
      } on StaleLibrary {
        storageError = 'Otra pestaña guardó cambios. Copiá tus cambios pendientes y recargá.';
      } catch (_) {
        storageError =
            'No se pudo guardar. Revisá el espacio disponible y reintentá.';
      }
      if (!_closed && previous != storageError) notifyListeners();
    });
  }

  void retrySave() => _changed();

  void showMine(bool active) {
    mineOnly = active;
    clearRecipeFilters();
  }

  Future<bool> saveRecipe(Recipe recipe) async {
    _recipeRepo.upsert(recipe);
    _dirtyRecipes.add(recipe.id);
    _changed();
    await flushed;
    return storageError == null;
  }

  Future<bool> deleteRecipe(String id) async {
    if (recipeById(id)?.personal != true) return false;
    for (final entry in _plannerRepo.getAllEntries().where(
      (e) => e.recipeId == id,
    )) {
      _plannerRepo.removeEntry(entry.id);
    }
    _recipeRepo.delete(id);
    _dirtyRecipes.add(id);
    _changed();
    await flushed;
    return storageError == null;
  }

  // Navigation
  void navigateTo(AppDestination destination) {
    if (_destination == destination) return;
    _destination = destination;
    notifyListeners();
  }

  // Theme & Profile
  void toggleThemeMode() {
    _themeMode = _themeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
    _changed();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    _changed();
  }

  void updateProfileName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _profileName = trimmed;
    _changed();
  }

  void updateTargets(NutritionTargets updated) {
    _targets = updated;
    _changed();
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

  List<Recipe> get filteredRecipes => searchRecipes(
    allRecipes.where((r) => !mineOnly || r.personal),
    _recipeFilter,
  );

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
    _changed();
  }

  List<DateTime> get pastMenuDays {
    final todayKey = DateFormatter.toDateKey(today);
    final dates = {
      for (final entry in _plannerRepo.getAllEntries())
        if (entry.dateKey.compareTo(todayKey) < 0 &&
            recipeById(entry.recipeId) != null)
          DateTime.parse(entry.dateKey),
    };
    return dates.toList()..sort((a, b) => b.compareTo(a));
  }

  List<String> menuTitles(DateTime date) {
    final entries =
        _plannerRepo.getEntriesForDate(DateFormatter.toDateKey(date)).toList()
          ..sort((a, b) => a.category.index.compareTo(b.category.index));
    return [
      for (final entry in entries)
        if (recipeById(entry.recipeId) case final recipe?) recipe.title,
    ];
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
    return selectedDayEntries
        .where((entry) {
          final recipe = _recipeRepo.getById(entry.recipeId);
          return recipe != null && _dashboardFilter.matches(recipe);
        })
        .toList(growable: false);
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
    _changed();
  }

  void removeMealEntry(String entryId) {
    _plannerRepo.removeEntry(entryId);
    _changed();
  }

  void addRecipeToSelectedDate(
    Recipe recipe, {
    MealCategory? category,
    int servings = 1,
  }) {
    _customMealCounter++;
    final entry = MealEntry(
      id: 'custom_meal_$_customMealCounter',
      dateKey: selectedDateKey,
      category: category ?? recipe.category,
      recipeId: recipe.id,
      servings: servings.clamp(1, 12),
    );
    _plannerRepo.addEntry(entry);
    _changed();
  }

  final _stock = <String, PantryStock>{};
  List<PantryStock> get stock =>
      _stock.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  bool covers(RecipeIngredient ingredient) {
    final required = PantryStock(
      ingredient.name,
      ingredient.quantity,
      ingredient.unit,
    );
    return (_stock[required.key]?.baseAmount ?? 0) + 1e-8 >=
        required.baseAmount;
  }

  bool setStock(PantryStock item, {String? previousKey}) {
    if (item.name.trim().isEmpty ||
        !item.quantity.isFinite ||
        item.quantity <= 0 ||
        item.quantity > 1000000 ||
        !PantryStock.units.contains(item.unit)) {
      return false;
    }
    if (item.key != previousKey && _stock.containsKey(item.key)) return false;
    if (previousKey != null) _stock.remove(previousKey);
    _stock[item.key] = item;
    _changed();
    return true;
  }

  void removeStock(String key) {
    if (_stock.remove(key) != null) _changed();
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
        final code = ingredient.food?.code ?? '';
        final key =
            '${code.isEmpty ? '' : '$code|'}${NumberFormatter.normalizeForSearch(ingredient.name)}|${ingredient.unit}';
        final existing = aggregated[key];
        final addQty = ingredient.quantity * factor;
        if (existing == null) {
          aggregated[key] = _AggregatedIngredient(
            id: 'ing_$key',
            name: ingredient.name,
            quantity: addQty,
            unit: ingredient.unit,
            group: ingredient.group,
            product: ingredient.food,
            inPantry: false,
          );
        } else {
          existing.quantity += addQty;
        }
      }
    }

    // Allocate each stock quantity only once, including mixed g/kg or ml/l rows.
    final remaining = {for (final item in stock) item.key: item.baseAmount};
    final items = aggregated.values.map((agg) {
      final key = PantryStock.keyFor(agg.name, agg.unit);
      final available = remaining[key] ?? 0;
      final scale = agg.unit == 'kg' || agg.unit == 'l' ? 1000.0 : 1.0;
      final needed = agg.quantity * scale;
      remaining[key] = (available - needed)
          .clamp(0.0, double.infinity)
          .toDouble();
      agg.inPantry = available + 1e-8 >= needed;
      if (!agg.inPantry && available > 0) {
        final unit = scale == 1 ? agg.unit : (agg.unit == 'kg' ? 'g' : 'ml');
        return ShoppingItem(
          id: agg.id,
          name: agg.name,
          group: agg.group,
          product: agg.product,
          checked: checkedIds.contains(agg.id),
          quantityLabel:
              '${NumberFormatter.formatQuantity(needed - available)} $unit',
        );
      }
      final qtyLabel = agg.unit == 'u'
          ? NumberFormatter.formatQuantity(agg.quantity)
          : '${NumberFormatter.formatQuantity(agg.quantity)} ${agg.unit}';
      return ShoppingItem(
        id: agg.id,
        name: agg.name,
        quantityLabel: qtyLabel,
        group: agg.group,
        product: agg.product,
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
    _changed();
  }

  void addCustomShoppingItem({
    required String name,
    required String quantityLabel,
    FoodLabel? product,
    required IngredientGroup group,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _customItemCounter++;
    _shoppingRepo.addCustomItem(
      ShoppingItem(
        id: 'custom_item_$_customItemCounter',
        name: trimmed,
        product: product,
        quantityLabel: quantityLabel.trim().isEmpty
            ? '1'
            : quantityLabel.trim(),
        group: group,
        isCustom: true,
      ),
    );
    _changed();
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
    this.product,
  });

  final String id;
  final String name;
  double quantity;
  final String unit;
  final IngredientGroup group;
  bool inPantry;
  final FoodLabel? product;
}
