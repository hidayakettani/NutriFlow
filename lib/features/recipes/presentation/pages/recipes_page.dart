import 'package:material_ui/material_ui.dart';

import '../../../../app/app_state.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/preview_banner.dart';
import '../widgets/recipe_card.dart';
import '../widgets/recipe_filter_bar.dart';
import 'recipe_detail_page.dart';

/// Responsive catalog displaying all 16 demo recipes with full filtering.
///
/// Uses content-sized [Wrap] cards so typography scaling never causes
/// fixed-aspect-ratio overflow on narrow mobile screens.
class RecipesPage extends StatelessWidget {
  const RecipesPage({super.key, required this.state});

  final NutriFlowState state;

  int _columnsForWidth(double width) {
    if (width >= 1060) return 3;
    if (width >= 660) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;
    final recipes = state.filteredRecipes;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppConstants.desktopMaxWidth),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= AppConstants.tabletBreakpoint;
            final horizontalPad = isWide ? 28.0 : 18.0;
            final cols = _columnsForWidth(constraints.maxWidth);
            const spacing = 18.0;
            final contentWidth = constraints.maxWidth - (horizontalPad * 2);
            final cardWidth = (contentWidth - spacing * (cols - 1)) / cols;

            return ListView(
              padding: EdgeInsets.fromLTRB(horizontalPad, 20, horizontalPad, 32),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.recipesTitle,
                            style: isWide
                                ? context.textTheme.displaySmall
                                : context.textTheme.headlineLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppStrings.recipesSubtitle,
                            style: context.textTheme.bodyLarge?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${recipes.length} / ${state.allRecipes.length}',
                      style: context.textTheme.labelLarge?.copyWith(
                        color: colors.forest,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                RecipeFilterBar(
                  filter: state.recipeFilter,
                  onFilterChanged: state.updateRecipeFilter,
                  onClear: state.clearRecipeFilters,
                ),
                const SizedBox(height: AppSpacing.md),
                const PreviewBanner(
                  badgeLabel: AppStrings.demoBadge,
                  message:
                      'Los valores nutricionales son ilustrativos y los favoritos se mantienen solo durante esta sesión.',
                ),
                const SizedBox(height: AppSpacing.lg),
                if (recipes.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off_rounded, size: 46, color: colors.sage),
                        const SizedBox(height: 12),
                        Text(
                          AppStrings.noRecipesFound,
                          style: context.textTheme.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          AppStrings.noRecipesFoundSubtitle,
                          style: context.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: state.clearRecipeFilters,
                          icon: const Icon(Icons.clear_all_rounded),
                          label: const Text(AppStrings.clearFilters),
                        ),
                      ],
                    ),
                  )
                else
                  Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final recipe in recipes)
                        SizedBox(
                          width: cardWidth,
                          child: RecipeCard(
                            recipe: recipe,
                            showCuisineBadge: true,
                            onTap: () => showRecipeDetail(
                              context,
                              state: state,
                              recipe: recipe,
                            ),
                            onToggleFavorite: () =>
                                state.toggleFavorite(recipe.id),
                          ),
                        ),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
