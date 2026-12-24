import '../entities/meal_entry.dart';

/// Repository abstraction for reading and updating planned weekly meals.
abstract interface class MealPlannerRepository {
  List<MealEntry> getEntriesForDate(String dateKey);
  List<MealEntry> getAllEntries();
  void addEntry(MealEntry entry);
  void updateServings(String entryId, int servings);
  void removeEntry(String entryId);
}
