import '../../../../kitchen/documents.dart';
import '../../../../shared/widgets/food_picker.dart';

import 'package:material_ui/material_ui.dart';

import '../../../../app/app_state.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/preview_banner.dart';
import '../../../recipes/domain/entities/recipe.dart';
import '../../domain/entities/shopping_item.dart';

/// Shopping list view faithfully reproducing the approved mobile mockup:
/// "Lista de compras", sage "Ya tenés en casa" card, grouped checkboxes,
/// quantities aligned right, and "+ Agregar producto" action.
class ShoppingListPage extends StatelessWidget {
  const ShoppingListPage({super.key, required this.state});

  final NutriFlowState state;

  IconData _iconForGroup(IngredientGroup group) {
    return switch (group) {
      IngredientGroup.proteinas => Icons.set_meal_outlined,
      IngredientGroup.frutasYVerduras => Icons.eco_outlined,
      IngredientGroup.lacteos => Icons.egg_outlined,
      IngredientGroup.almacen => Icons.inventory_2_outlined,
    };
  }

  Future<void> _showAddProductDialog(BuildContext context, {FoodLabel? food}) {
    final messenger = ScaffoldMessenger.of(context);
    final nameCtrl = TextEditingController(text: food?.name ?? '');
    final qtyCtrl = TextEditingController(text: '1');
    var group = food?.group ?? IngredientGroup.almacen;

    return showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            AppStrings.addProductTitle,
            style: context.textTheme.headlineSmall,
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: AppStrings.productNameLabel,
                    hintText: 'Ej: Palta, yerba, pan integral',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: qtyCtrl,
                  decoration: const InputDecoration(
                    labelText: AppStrings.productQuantityLabel,
                    hintText: 'Ej: 200 g, 2, 1 paquete',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<IngredientGroup>(
                  initialValue: group,
                  decoration: const InputDecoration(
                    labelText: AppStrings.productCategoryLabel,
                  ),
                  items: [
                    for (final g in IngredientGroup.values)
                      DropdownMenuItem(value: g, child: Text(g.label)),
                  ],
                  onChanged: (value) {
                    if (value != null) setDialogState(() => group = value);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(AppStrings.cancel),
            ),
            FilledButton(
              onPressed: () {
                state.addCustomShoppingItem(
                  name: nameCtrl.text,
                  product: nameCtrl.text == food?.name ? food : null,
                  quantityLabel: qtyCtrl.text,
                  group: group,
                );
                Navigator.of(dialogContext).pop();
                messenger.showSnackBar(
                  const SnackBar(content: Text(AppStrings.sessionOnlyNotice)),
                );
              },
              child: const Text(AppStrings.saveVerb),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      nameCtrl.dispose();
      qtyCtrl.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;
    final allItems = state.buildShoppingItems();
    final pantryItems = allItems
        .where((i) => i.inPantry && !i.isCustom)
        .toList();
    final buyItems = allItems.where((i) => !i.inPantry || i.isCustom).toList();
    final checkedCount = buyItems.where((i) => i.checked).length;

    final grouped = <IngredientGroup, List<ShoppingItem>>{};
    for (final group in IngredientGroup.values) {
      final matches = buyItems.where((item) => item.group == group).toList();
      if (matches.isNotEmpty) grouped[group] = matches;
    }

    final subtitle = state.shoppingFullWeek
        ? DateFormatter.formatWeekRange(state.currentWeekDays.first)
        : 'Menú del ${DateFormatter.weekdayLower(state.selectedDate)}';

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.shoppingTitle,
                        style:
                            MediaQuery.sizeOf(context).width >=
                                AppConstants.tabletBreakpoint
                            ? context.textTheme.displaySmall
                            : context.textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 15,
                            color: colors.terracotta,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              subtitle,
                              style: context.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$checkedCount/${buyItems.length} ${AppStrings.shoppingCheckedSummary}',
                  style: context.textTheme.labelMedium?.copyWith(
                    color: colors.forest,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Scope toggle: selected day vs full week
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text(AppStrings.shoppingWeekScope),
                  icon: Icon(Icons.today_rounded, size: 17),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(AppStrings.shoppingFullWeekScope),
                  icon: Icon(Icons.date_range_rounded, size: 17),
                ),
              ],
              selected: {state.shoppingFullWeek},
              onSelectionChanged: (selection) =>
                  state.setShoppingScope(fullWeek: selection.first),
            ),
            const SizedBox(height: AppSpacing.md),

            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => exportPdf(context, subtitle, [
                  for (final i in buyItems)
                    '${i.checked ? "[x]" : "[ ]"} ${i.name} · ${i.quantityLabel}',
                ]),
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: const Text('Exportar compras'),
              ),
            ),
            // "Ya tenés en casa" sage card (mirrors approved mobile mockup)
            if (pantryItems.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: colors.sageSoft,
                  borderRadius: AppRadii.cardRadius,
                  border: Border.all(color: colors.sage.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.alreadyAtHomeTitle,
                            style: context.textTheme.titleMedium?.copyWith(
                              color: colors.forest,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            pantryItems.map((i) => i.name).join(', '),
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: colors.forest.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: colors.surface.withValues(alpha: 0.72),
                        borderRadius: AppRadii.buttonRadius,
                      ),
                      child: Icon(
                        Icons.shopping_bag_outlined,
                        color: colors.terracotta,
                        size: 26,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],

            // Grouped ingredient sections
            if (grouped.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    AppStrings.shoppingEmptyDay,
                    style: context.textTheme.bodyLarge,
                  ),
                ),
              )
            else
              for (final entry in grouped.entries) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colors.sageSoft.withValues(alpha: 0.85),
                    borderRadius: AppRadii.buttonRadius,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _iconForGroup(entry.key),
                        size: 17,
                        color: colors.forest,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        entry.key.label,
                        style: context.textTheme.titleSmall?.copyWith(
                          color: colors.forest,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                for (final item in entry.value)
                  Container(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: colors.border.withValues(alpha: 0.55),
                        ),
                      ),
                    ),
                    child: CheckboxListTile(
                      value: item.checked,
                      subtitle: item.product?.code.isNotEmpty == true
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (item.product!.image.isNotEmpty)
                                  Image.network(
                                    item.product!.image,
                                    width: 54,
                                    height: 60,
                                    errorBuilder: (_, _, _) =>
                                        const SizedBox.shrink(),
                                  ),
                                if (item.product!.stores.isNotEmpty)
                                  Text(item.product!.stores),
                                const Text('Open Food Facts · CC BY-SA'),
                              ],
                            )
                          : null,
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                      onChanged: (_) => state.toggleShoppingItem(item.id),
                      title: Text(
                        item.name,
                        style: context.textTheme.bodyLarge?.copyWith(
                          decoration: item.checked
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          color: item.checked
                              ? colors.textSecondary
                              : colors.textPrimary,
                        ),
                      ),
                      secondary: Text(
                        item.quantityLabel,
                        style: context.textTheme.labelLarge?.copyWith(
                          color: item.checked
                              ? colors.textSecondary
                              : colors.forest,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
              ],

            FilledButton.tonalIcon(
              onPressed: () async {
                final food = await pickFood(context, shopping: true);
                if (food != null && context.mounted) {
                  await _showAddProductDialog(context, food: food);
                }
              },
              icon: const Icon(Icons.storefront_outlined),
              label: const Text('Buscar productos y tiendas'),
            ),
            // "+ Agregar producto"  button (mirrors mobile mockup)
            OutlinedButton.icon(
              onPressed: () => _showAddProductDialog(context),
              icon: const Icon(Icons.add_rounded, size: 19),
              label: const Text(AppStrings.addProduct),
            ),
            const SizedBox(height: AppSpacing.md),
            const PreviewBanner(
              badgeLabel: AppStrings.demoBadge,
              message: AppStrings.shoppingHint,
            ),
          ],
        ),
      ),
    );
  }
}
