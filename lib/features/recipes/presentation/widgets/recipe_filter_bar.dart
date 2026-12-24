import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/cuisine_type.dart';
import '../../domain/entities/recipe_filter.dart';

/// Full interactive filter bar supporting search, cuisine chips, nutrition
/// constraints, prep time, ingredient matching, and favorites.
class RecipeFilterBar extends StatefulWidget {
  const RecipeFilterBar({
    super.key,
    required this.filter,
    required this.onFilterChanged,
    required this.onClear,
  });

  final RecipeFilter filter;
  final ValueChanged<RecipeFilter> onFilterChanged;
  final VoidCallback onClear;

  @override
  State<RecipeFilterBar> createState() => _RecipeFilterBarState();
}

class _RecipeFilterBarState extends State<RecipeFilterBar> {
  late final TextEditingController _searchController;
  late final TextEditingController _ingredientController;
  bool _showAdvanced = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.filter.searchQuery);
    _ingredientController =
        TextEditingController(text: widget.filter.ingredientQuery);
  }

  @override
  void didUpdateWidget(covariant RecipeFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.filter.searchQuery != _searchController.text) {
      _searchController.text = widget.filter.searchQuery;
    }
    if (widget.filter.ingredientQuery != _ingredientController.text) {
      _ingredientController.text = widget.filter.ingredientQuery;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _ingredientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;
    final filter = widget.filter;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search field
        TextField(
          controller: _searchController,
          onChanged: (value) =>
              widget.onFilterChanged(filter.copyWith(searchQuery: value)),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: AppStrings.searchHint,
            prefixIcon: Icon(Icons.search_rounded, color: colors.textSecondary),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    tooltip: AppStrings.clearFilters,
                    icon: const Icon(Icons.close_rounded, size: 19),
                    onPressed: () {
                      _searchController.clear();
                      widget.onFilterChanged(filter.copyWith(searchQuery: ''));
                    },
                  )
                : null,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Quick toggles + cuisine chips row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                selected: filter.highProteinOnly,
                avatar: Icon(
                  Icons.fitness_center_rounded,
                  size: 15,
                  color: filter.highProteinOnly
                      ? colors.forest
                      : colors.textSecondary,
                ),
                label: const Text(AppStrings.filterHighProtein),
                onSelected: (value) => widget.onFilterChanged(
                  filter.copyWith(highProteinOnly: value),
                ),
              ),
              const SizedBox(width: 8),
              FilterChip(
                selected: filter.favoritesOnly,
                avatar: Icon(
                  filter.favoritesOnly
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 15,
                  color: filter.favoritesOnly
                      ? colors.terracotta
                      : colors.textSecondary,
                ),
                label: const Text(AppStrings.filterFavoritesOnly),
                onSelected: (value) => widget.onFilterChanged(
                  filter.copyWith(favoritesOnly: value),
                ),
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: Icon(
                  _showAdvanced
                      ? Icons.expand_less_rounded
                      : Icons.tune_rounded,
                  size: 16,
                  color: colors.forest,
                ),
                label: Text(
                  filter.activeFilterCount > 0
                      ? '${AppStrings.moreFilters} (${filter.activeFilterCount})'
                      : AppStrings.moreFilters,
                ),
                onPressed: () => setState(() => _showAdvanced = !_showAdvanced),
              ),
              const SizedBox(width: 8),
              if (filter.hasActiveFilters)
                TextButton.icon(
                  onPressed: widget.onClear,
                  icon: const Icon(Icons.clear_all_rounded, size: 17),
                  label: const Text(AppStrings.clearFilters),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),

        // Cuisine chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text(AppStrings.all),
                  selected: filter.cuisine == null,
                  onSelected: (_) => widget.onFilterChanged(
                    filter.copyWith(clearCuisine: true),
                  ),
                ),
              ),
              for (final cuisine in CuisineType.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cuisine.label),
                    selected: filter.cuisine == cuisine,
                    onSelected: (selected) => widget.onFilterChanged(
                      selected
                          ? filter.copyWith(cuisine: cuisine)
                          : filter.copyWith(clearCuisine: true),
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Expandable numeric & ingredient filters
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 220),
          crossFadeState: _showAdvanced
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          firstChild: const SizedBox.shrink(),
          secondChild: Container(
            margin: const EdgeInsets.only(top: AppSpacing.sm),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: AppRadii.cardRadius,
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _ingredientController,
                  onChanged: (value) => widget.onFilterChanged(
                    filter.copyWith(ingredientQuery: value),
                  ),
                  decoration: const InputDecoration(
                    labelText: AppStrings.filterIngredient,
                    hintText: AppStrings.filterIngredientHint,
                    prefixIcon: Icon(Icons.eco_outlined, size: 19),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _DropdownFilterChip<int>(
                      label: AppStrings.filterMaxCalories,
                      value: filter.maxCalories,
                      options: const [400, 500, 600, 750],
                      format: (v) => '≤ $v kcal',
                      onChanged: (v) => widget.onFilterChanged(
                        v == null
                            ? filter.copyWith(clearMaxCalories: true)
                            : filter.copyWith(maxCalories: v),
                      ),
                    ),
                    _DropdownFilterChip<int>(
                      label: AppStrings.filterMinProtein,
                      value: filter.minProtein,
                      options: const [15, 25, 35, 45],
                      format: (v) => '≥ $v g',
                      onChanged: (v) => widget.onFilterChanged(
                        v == null
                            ? filter.copyWith(clearMinProtein: true)
                            : filter.copyWith(minProtein: v),
                      ),
                    ),
                    _DropdownFilterChip<int>(
                      label: AppStrings.filterMaxTime,
                      value: filter.maxPrepMinutes,
                      options: const [15, 25, 35, 50],
                      format: (v) => '≤ $v min',
                      onChanged: (v) => widget.onFilterChanged(
                        v == null
                            ? filter.copyWith(clearMaxPrepMinutes: true)
                            : filter.copyWith(maxPrepMinutes: v),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DropdownFilterChip<T> extends StatelessWidget {
  const _DropdownFilterChip({
    required this.label,
    required this.value,
    required this.options,
    required this.format,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final List<T> options;
  final String Function(T) format;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: value != null ? colors.sageSoft : colors.background,
        borderRadius: AppRadii.pillRadius,
        border: Border.all(
          color: value != null ? colors.forest : colors.border,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T?>(
          value: value,
          isDense: true,
          borderRadius: AppRadii.buttonRadius,
          hint: Text(label, style: context.textTheme.labelMedium),
          items: [
            DropdownMenuItem<T?>(
              value: null,
              child: Text('$label: todas'),
            ),
            for (final opt in options)
              DropdownMenuItem<T?>(
                value: opt,
                child: Text('$label ${format(opt)}'),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
