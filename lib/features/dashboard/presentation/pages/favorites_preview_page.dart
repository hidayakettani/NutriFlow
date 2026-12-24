import 'package:material_ui/material_ui.dart';

import '../../../../app/app_state.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../recipes/presentation/pages/recipe_detail_page.dart';
import '../../../recipes/presentation/widgets/recipe_card.dart';

/// Displays all recipes marked as favorites during the current session.
class FavoritesPreviewPage extends StatelessWidget {
  const FavoritesPreviewPage({super.key, required this.state});

  final NutriFlowState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;
    final favorites = state.favoriteRecipes;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppConstants.desktopMaxWidth),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 1100
                ? 3
                : constraints.maxWidth >= 680
                    ? 2
                    : 1;

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
              children: [
                Text(AppStrings.favoritesTitle, style: context.textTheme.headlineLarge),
                const SizedBox(height: 6),
                Text(AppStrings.favoritesSubtitle, style: context.textTheme.bodyLarge),
                const SizedBox(height: AppSpacing.lg),
                if (favorites.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: AppRadii.cardRadius,
                      border: Border.all(color: colors.border),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.favorite_border_rounded, size: 42, color: colors.terracotta),
                        const SizedBox(height: 12),
                        Text(AppStrings.favoritesEmptyTitle, style: context.textTheme.titleLarge),
                        const SizedBox(height: 6),
                        Text(AppStrings.favoritesEmptySubtitle, style: context.textTheme.bodyMedium),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: () => state.navigateTo(AppDestination.recipes),
                          child: const Text(AppStrings.exploreRecipes),
                        ),
                      ],
                    ),
                  )
                else
                  Wrap(
                    spacing: 18,
                    runSpacing: 18,
                    children: [
                      for (final recipe in favorites)
                        SizedBox(
                          width: (constraints.maxWidth - 40 - 18 * (cols - 1)) / cols,
                          child: RecipeCard(
                            recipe: recipe,
                            showCuisineBadge: true,
                            onTap: () => showRecipeDetail(
                              context,
                              state: state,
                              recipe: recipe,
                            ),
                            onToggleFavorite: () => state.toggleFavorite(recipe.id),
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
