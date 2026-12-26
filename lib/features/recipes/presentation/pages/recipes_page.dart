import '../../../../kitchen/actions.dart';
import '../../../../kitchen/documents.dart';
import 'recipe_editor.dart';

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

/// Responsive catalog displaying personal and bundled recipes with full filtering.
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
        constraints: const BoxConstraints(
          maxWidth: AppConstants.desktopMaxWidth,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide =
                constraints.maxWidth >= AppConstants.tabletBreakpoint;
            final horizontalPad = isWide ? 28.0 : 18.0;
            final cols = _columnsForWidth(constraints.maxWidth);
            const spacing = 18.0;
            final contentWidth = constraints.maxWidth - (horizontalPad * 2);
            final cardWidth = (contentWidth - spacing * (cols - 1)) / cols;

            return ListView(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                20,
                horizontalPad,
                32,
              ),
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
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: () => editRecipe(context, state),
                      icon: const Icon(Icons.add),
                      label: const Text('Crear receta'),
                    ),
                    IconButton(
                      tooltip: 'Importar receta',
                      icon: const Icon(Icons.upload_file_outlined),
                      onPressed: () async {
                        final draft = await importRecipe(context);
                        if (draft != null && context.mounted) {
                          await editRecipe(context, state, draft: draft);
                        }
                      },
                    ),
                    if (recipes.isNotEmpty)
                      TextButton.icon(
                        icon: const Icon(Icons.playlist_add),
                        label: const Text('Armar tanda'),
                        onPressed: () => chooseDishes(context, state, recipes),
                      ),
                    ChoiceChip(
                      label: const Text('Todo el recetario'),
                      selected: !state.mineOnly,
                      onSelected: (_) => state.showMine(false),
                    ),
                    ChoiceChip(
                      label: const Text('Mis recetas'),
                      selected: state.mineOnly,
                      onSelected: (_) => state.showMine(true),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Probá “5 desayunos altos en proteína” o “3 cenas de menos de 400 kcal”.',
                ),
                RecipeFilterBar(
                  filter: state.recipeFilter,
                  onFilterChanged: state.updateRecipeFilter,
                  onClear: state.clearRecipeFilters,
                ),
                const SizedBox(height: AppSpacing.md),
                const PreviewBanner(
                  badgeLabel: AppStrings.demoBadge,
                  message: 'Las recetas de ejemplo usan valores ilustrativos. Tus recetas y fotos se guardan en este dispositivo o navegador.',
                ),
                const SizedBox(height: AppSpacing.lg),
                if (recipes.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 46,
                          color: colors.sage,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          AppStrings.noRecipesFound,
                          style: context.textTheme.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          state.mineOnly && !state.recipeFilter.hasActiveFilters
                              ? 'Creá tu primera receta o duplicá una del recetario.'
                              : AppStrings.noRecipesFoundSubtitle,
                          style: context.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () => state.showMine(false),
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
