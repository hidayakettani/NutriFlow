import '../../domain/entities/meal_entry.dart';
import '../../domain/repositories/meal_planner_repository.dart';
import '../datasources/demo_meal_plan_datasource.dart';

/// In-memory demo implementation of [MealPlannerRepository].
class MockMealPlannerRepository implements MealPlannerRepository {
  MockMealPlannerRepository({DateTime? anchorDate})
      : _entries = List.of(
          DemoMealPlanDatasource.buildCurrentWeekPlan(anchorDate ?? DateTime.now()),
        );

  final List<MealEntry> _entries;

  @override
  List<MealEntry> getEntriesForDate(String dateKey) {
    return _entries.where((entry) => entry.dateKey == dateKey).toList(growable: false);
  }

  @override
  List<MealEntry> getAllEntries() => List.unmodifiable(_entries);

  @override
  void addEntry(MealEntry entry) {
    _entries.add(entry);
  }

  @override
  void updateServings(String entryId, int servings) {
    final index = _entries.indexWhere((entry) => entry.id == entryId);
    if (index == -1) return;
    _entries[index] = _entries[index].copyWith(servings: servings.clamp(1, 12));
  }

  @override
  void removeEntry(String entryId) {
    _entries.removeWhere((entry) => entry.id == entryId);
  }
}
