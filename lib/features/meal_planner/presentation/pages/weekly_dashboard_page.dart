import 'package:material_ui/material_ui.dart';

import '../../../../app/app_state.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/models/cuisine_type.dart';
import '../../../recipes/presentation/pages/recipe_detail_page.dart';
import '../../../recipes/presentation/widgets/recipe_card.dart';
import '../widgets/daily_nutrition_banner.dart';
import '../widgets/quick_actions_row.dart';
import '../widgets/weekly_calendar_strip.dart';

/// Main "Mi semana" dashboard faithfully reproducing the approved visual mockup.
class WeeklyDashboardPage extends StatelessWidget {
  const WeeklyDashboardPage({super.key, required this.state});

  final NutriFlowState state;

  Future<void> _showAddRecipePreview(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          AppStrings.addRecipePreviewTitle,
          style: dialogContext.textTheme.headlineSmall,
        ),
        content: Text(
          AppStrings.addRecipePreviewBody,
          style: dialogContext.textTheme.bodyLarge,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              state.navigateTo(AppDestination.recipes);
            },
            child: const Text(AppStrings.exploreRecipes),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(AppStrings.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;
    final selectedDate = state.selectedDate;
    final weekdayLower = DateFormatter.weekdayLower(selectedDate);
    final entries = state.visibleSelectedDayEntries;
    final totals = state.selectedDayNutrition;
    final filter = state.dashboardFilter;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppConstants.desktopMaxWidth),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= AppConstants.tabletBreakpoint;
            final horizontalPad = isWide ? 28.0 : 18.0;
            final columns = constraints.maxWidth >= 1040
                ? 3
                : constraints.maxWidth >= 660
                    ? 2
                    : 1;

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                isWide ? 24 : 12,
                horizontalPad,
                32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header row: Greeting + dynamic date | Weekly calendar strip
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: _GreetingHeader(
                            profileName: state.profileName,
                            dateLabel: DateFormatter.formatFullDate(selectedDate),
                            isWide: true,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        WeeklyCalendarStrip(
                          weekDays: state.currentWeekDays,
                          selectedDate: selectedDate,
                          today: state.today,
                          onSelectDate: state.selectDate,
                          onPreviousWeek: state.previousWeek,
                          onNextWeek: state.nextWeek,
                          onGoToToday: state.goToToday,
                        ),
                      ],
                    )
                  else ...[
                    _GreetingHeader(
                      profileName: state.profileName,
                      dateLabel: DateFormatter.formatFullDate(selectedDate),
                      isWide: false,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    WeeklyCalendarStrip(
                      weekDays: state.currentWeekDays,
                      selectedDate: selectedDate,
                      today: state.today,
                      onSelectDate: state.selectDate,
                      onPreviousWeek: state.previousWeek,
                      onNextWeek: state.nextWeek,
                      onGoToToday: state.goToToday,
                      compact: true,
                    ),
                  ],

                  const SizedBox(height: AppSpacing.lg),

                  // Sage daily nutrition banner
                  DailyNutritionBanner(
                    totals: totals,
                    targets: state.targets,
                    onEditTargets: () => showEditTargetsDialog(
                      context,
                      current: state.targets,
                      onSave: (updated) {
                        state.updateTargets(updated);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(AppStrings.sessionOnlyNotice),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Menu section header + compact mockup-style filter dropdown pills
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          AppStrings.dayMenuTitle(weekdayLower),
                          style: context.textTheme.headlineLarge?.copyWith(
                            fontSize: isWide ? 28 : 24,
                          ),
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _DashboardCuisineDropdown(
                              selected: filter.cuisine,
                              onChanged: (cuisine) => state.updateDashboardFilter(
                                cuisine == null
                                    ? filter.copyWith(clearCuisine: true)
                                    : filter.copyWith(cuisine: cuisine),
                              ),
                            ),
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
                              onSelected: (selected) => state.updateDashboardFilter(
                                filter.copyWith(highProteinOnly: selected),
                              ),
                            ),
                            if (filter.hasActiveFilters)
                              IconButton(
                                tooltip: AppStrings.clearFilters,
                                onPressed: state.clearDashboardFilters,
                                icon: const Icon(Icons.close_rounded, size: 18),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // Planned meal cards
                  if (entries.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: AppRadii.cardRadius,
                        border: Border.all(color: colors.border),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.restaurant_menu_rounded,
                              size: 40, color: colors.sage),
                          const SizedBox(height: 12),
                          Text(
                            filter.hasActiveFilters
                                ? AppStrings.noRecipesFound
                                : AppStrings.emptyDayTitle,
                            style: context.textTheme.titleLarge,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            filter.hasActiveFilters
                                ? AppStrings.noRecipesFoundSubtitle
                                : AppStrings.emptyDaySubtitle,
                            style: context.textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: filter.hasActiveFilters
                                ? state.clearDashboardFilters
                                : () => state.navigateTo(AppDestination.recipes),
                            icon: Icon(
                              filter.hasActiveFilters
                                  ? Icons.clear_all_rounded
                                  : Icons.explore_outlined,
                              size: 18,
                            ),
                            label: Text(
                              filter.hasActiveFilters
                                  ? AppStrings.clearFilters
                                  : AppStrings.exploreRecipes,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, gridConstraints) {
                        const spacing = 18.0;
                        final itemWidth =
                            (gridConstraints.maxWidth - spacing * (columns - 1)) /
                                columns;
                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            for (final entry in entries)
                              Builder(
                                builder: (context) {
                                  final recipe = state.recipeById(entry.recipeId);
                                  if (recipe == null) {
                                    return const SizedBox.shrink();
                                  }
                                  return SizedBox(
                                    width: itemWidth,
                                    child: RecipeCard(
                                      recipe: recipe,
                                      servings: entry.servings,
                                      onServingsChanged: (value) =>
                                          state.updateMealServings(entry.id, value),
                                      onToggleFavorite: () =>
                                          state.toggleFavorite(recipe.id),
                                      onTap: () => showRecipeDetail(
                                        context,
                                        state: state,
                                        recipe: recipe,
                                      ),
                                    ),
                                  );
                                },
                              ),
                          ],
                        );
                      },
                    ),

                  const SizedBox(height: AppSpacing.xl),

                  // Quick actions matching approved layout
                  QuickActionsRow(
                    state: state,
                    onAddRecipePreview: () => _showAddRecipePreview(context),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({
    required this.profileName,
    required this.dateLabel,
    required this.isWide,
  });

  final String profileName;
  final String dateLabel;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.greeting(profileName),
          style: isWide
              ? context.textTheme.displaySmall?.copyWith(fontSize: 40)
              : context.textTheme.headlineLarge?.copyWith(fontSize: 32),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 16,
              color: colors.terracotta,
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                dateLabel,
                style: context.textTheme.bodyLarge?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DashboardCuisineDropdown extends StatelessWidget {
  const _DashboardCuisineDropdown({
    required this.selected,
    required this.onChanged,
  });

  final CuisineType? selected;
  final ValueChanged<CuisineType?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;

    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadii.pillRadius,
        border: Border.all(
          color: selected != null ? colors.forest : colors.border,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<CuisineType?>(
          value: selected,
          isDense: true,
          borderRadius: AppRadii.buttonRadius,
          icon: Icon(Icons.keyboard_arrow_down_rounded,
              size: 18, color: colors.textSecondary),
          hint: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.ramen_dining_outlined, size: 15, color: colors.terracotta),
              const SizedBox(width: 6),
              Text(AppStrings.filterCuisine, style: context.textTheme.labelMedium),
            ],
          ),
          items: [
            const DropdownMenuItem<CuisineType?>(
              value: null,
              child: Text(AppStrings.all),
            ),
            for (final cuisine in CuisineType.values)
              DropdownMenuItem<CuisineType?>(
                value: cuisine,
                child: Text(cuisine.label),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
