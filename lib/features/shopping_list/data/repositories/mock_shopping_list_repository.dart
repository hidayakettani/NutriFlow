import '../../domain/entities/shopping_item.dart';
import '../../domain/repositories/shopping_list_repository.dart';

/// In-memory demo implementation of [ShoppingListRepository].
class MockShoppingListRepository implements ShoppingListRepository {
  final Set<String> _checkedIds = {};
  final List<ShoppingItem> _customItems = [];

  @override
  Set<String> getCheckedIds() => Set.unmodifiable(_checkedIds);

  @override
  void toggleChecked(String itemId) {
    if (!_checkedIds.add(itemId)) {
      _checkedIds.remove(itemId);
    }
  }

  @override
  List<ShoppingItem> getCustomItems() => List.unmodifiable(_customItems);

  @override
  void addCustomItem(ShoppingItem item) {
    _customItems.add(item);
  }
}
