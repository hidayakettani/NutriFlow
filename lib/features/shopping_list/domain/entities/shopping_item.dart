import '../../../recipes/domain/entities/recipe.dart';

/// Shopping list line item derived from planned recipes or added manually.
class ShoppingItem {
  const ShoppingItem({
    required this.id,
    required this.name,
    required this.quantityLabel,
    required this.group,
    this.checked = false,
    this.inPantry = false,
    this.isCustom = false,
    this.product,
  });

  final String id;
  final String name;
  final String quantityLabel;
  final IngredientGroup group;
  final bool checked;
  final bool inPantry;
  final bool isCustom;
  final FoodLabel? product;

  ShoppingItem copyWith({bool? checked}) {
    return ShoppingItem(
      id: id,
      name: name,
      quantityLabel: quantityLabel,
      group: group,
      checked: checked ?? this.checked,
      inPantry: inPantry,
      isCustom: isCustom,
      product: product,
    );
  }
}
