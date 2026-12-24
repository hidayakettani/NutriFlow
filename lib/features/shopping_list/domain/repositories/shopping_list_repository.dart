import '../entities/shopping_item.dart';

/// Repository abstraction for manual shopping items and checked states.
abstract interface class ShoppingListRepository {
  Set<String> getCheckedIds();
  void toggleChecked(String itemId);
  List<ShoppingItem> getCustomItems();
  void addCustomItem(ShoppingItem item);
}
