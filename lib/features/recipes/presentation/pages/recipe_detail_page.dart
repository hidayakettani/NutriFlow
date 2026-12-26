import '../../../../kitchen/actions.dart';
import 'recipe_editor.dart';
import '../../../../shared/widgets/protein_tools.dart';

import 'package:material_ui/material_ui.dart';

import '../../../../app/app_state.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../shared/widgets/nutrition_badge.dart';
import '../../../../shared/widgets/recipe_image.dart';
import '../../domain/entities/recipe.dart';

/// Opens the full recipe detail view in a responsive sheet/page.
Future<void> showRecipeDetail(
  BuildContext context, {
  required NutriFlowState state,
  required Recipe recipe,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => RecipeDetailPage(state: state, recipeId: recipe.id),
    ),
  );
}

/// Detailed editorial recipe view with proportional ingredients and nutrition.
class RecipeDetailPage extends StatefulWidget {
  const RecipeDetailPage({
    super.key,
    required this.state,
    required this.recipeId,
  });

  final NutriFlowState state;
  final String recipeId;

  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  late int _servings;

  @override
  void initState() {
    super.initState();
    final recipe = widget.state.recipeById(widget.recipeId);
    _servings = recipe?.defaultServings ?? 1;
  }

  Future<void> _manage(String action, Recipe recipe) async {
    if (action == 'delete') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('¿Eliminar esta receta?'),
          content: const Text(
            'También se quitará de todos los menús y se actualizará la lista de compras.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Eliminar'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      await widget.state.deleteRecipe(recipe.id);
      if (mounted) Navigator.pop(context);
      return;
    }
    final result = await editRecipe(
      context,
      widget.state,
      source: recipe,
      duplicate: action == 'copy',
    );
    if (!mounted || result == null) return;
    if (action == 'copy') {
      Navigator.pop(context);
    } else {
      setState(() => _servings = result.defaultServings);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;

    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final recipe = widget.state.recipeById(widget.recipeId);
        if (recipe == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text(AppStrings.noRecipesFound)),
          );
        }

        final factor = _servings / recipe.defaultServings;
        final totalNutrition = recipe.nutritionPerServing.scale(_servings);

        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppBar(
            title: Text(
              recipe.cuisine.label,
              style: context.textTheme.titleMedium,
            ),
            actions: [
              PopupMenuButton<String>(
                tooltip: 'Opciones de receta',
                onSelected: (action) => _manage(action, recipe),
                itemBuilder: (_) => [
                  if (recipe.personal)
                    const PopupMenuItem(
                      value: 'edit',
                      child: Text('Editar receta'),
                    ),
                  const PopupMenuItem(
                    value: 'copy',
                    child: Text('Duplicar receta'),
                  ),
                  if (recipe.personal)
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Eliminar receta'),
                    ),
                ],
              ),

              IconButton(
                tooltip: recipe.isFavorite
                    ? AppStrings.favoriteRemoveTooltip
                    : AppStrings.favoriteAddTooltip,
                onPressed: () => widget.state.toggleFavorite(recipe.id),
                icon: Icon(
                  recipe.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: recipe.isFavorite
                      ? colors.terracotta
                      : colors.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 36),
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.all(
                        Radius.circular(AppRadii.xl),
                      ),
                      child: AspectRatio(
                        aspectRatio: 16 / 10,
                        child: RecipeImage(
                          assetPath: recipe.imageAsset,
                          photo: recipe.photo,
                          semanticLabel: recipe.title,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        NutritionBadge(
                          label: recipe.category.label,
                          icon: recipe.category.icon,
                        ),
                        NutritionBadge(
                          label: recipe.cuisine.label,
                          icon: Icons.public_rounded,
                          backgroundColor: colors.sageSoft,
                          foregroundColor: colors.forest,
                        ),
                        NutritionBadge(
                          label:
                              '${recipe.prepMinutes} ${AppStrings.minutesShort}',
                          icon: Icons.schedule_rounded,
                          backgroundColor: colors.surfaceMuted,
                          foregroundColor: colors.textPrimary,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(recipe.title, style: context.textTheme.headlineLarge),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      recipe.description,
                      style: context.textTheme.bodyLarge?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    if (recipe.notes.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text('Mis notas · ${recipe.notes}'),
                      ),
                    // Servings selector + Add to day action
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: AppRadii.pillRadius,
                            border: Border.all(color: colors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.people_outline_rounded,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${AppStrings.servings}: ',
                                style: context.textTheme.labelMedium,
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: _servings > 1
                                    ? () => setState(() => _servings--)
                                    : null,
                                icon: const Icon(
                                  Icons.remove_circle_outline_rounded,
                                  size: 20,
                                ),
                              ),
                              Text(
                                '$_servings',
                                style: context.textTheme.titleMedium?.copyWith(
                                  color: colors.forest,
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: _servings < 12
                                    ? () => setState(() => _servings++)
                                    : null,
                                icon: const Icon(
                                  Icons.add_circle_outline_rounded,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                        FilledButton.icon(
                          onPressed: () {
                            widget.state.addRecipeToSelectedDate(
                              recipe,
                              servings: _servings,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(AppStrings.mealAddedSnackbar),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.calendar_today_rounded,
                            size: 17,
                          ),
                          label: Text(
                            '${AppStrings.addToDayLabel} '
                            '${DateFormatter.weekdayLower(widget.state.selectedDate)}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    OutlinedButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('Agregar mi proteína'),
                      onPressed: () async {
                        final copy = await chooseProtein(
                          context,
                          widget.state,
                          recipe,
                        );
                        if (copy == null || !context.mounted) return;
                        final saved = await widget.state.saveRecipe(copy);
                        if (!context.mounted || !saved) return;
                        await showRecipeDetail(
                          context,
                          state: widget.state,
                          recipe: copy,
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    // Nutrition box
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: colors.sageSoft,
                        borderRadius: AppRadii.cardRadius,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            recipe.personal || _servings != 1
                                ? 'Nutrición · $_servings porción(es)'
                                : AppStrings.nutritionPerServingTitle,
                            style: context.textTheme.titleSmall?.copyWith(
                              color: colors.forest,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              _MacroPill(
                                label: AppStrings.kcalUnit,
                                value: NumberFormatter.formatThousands(
                                  totalNutrition.calories,
                                ),
                              ),
                              _MacroPill(
                                label: AppStrings.proteinLabel,
                                value: '${totalNutrition.proteinGrams} g',
                              ),
                              _MacroPill(
                                label: AppStrings.carbsLabel,
                                value: '${totalNutrition.carbsGrams} g',
                              ),
                              _MacroPill(
                                label: AppStrings.fatLabel,
                                value: '${totalNutrition.fatGrams} g',
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            recipe.automatic
                                ? 'Estimación a partir de los ingredientes. Verificá cantidades y etiquetas.'
                                : recipe.personal || _servings != 1
                                ? 'Valores ingresados manualmente, ajustados a las porciones elegidas.'
                                : AppStrings.nutritionDemoFootnote,
                            style: context.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Ingredients
                    Text(
                      AppStrings.ingredientsTitle,
                      style: context.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: AppRadii.cardRadius,
                        border: Border.all(color: colors.border),
                      ),
                      child: Column(
                        children: [
                          for (
                            var i = 0;
                            i < recipe.ingredients.length;
                            i++
                          ) ...[
                            if (i > 0)
                              Divider(
                                color: colors.divider.withValues(alpha: 0.5),
                              ),
                            Builder(
                              builder: (context) {
                                final ing = recipe.ingredients[i].scaled(
                                  factor,
                                );
                                final qtyText = ing.unit == 'u'
                                    ? NumberFormatter.formatQuantity(
                                        ing.quantity,
                                      )
                                    : '${NumberFormatter.formatQuantity(ing.quantity)} ${ing.unit}';
                                return ListTile(
                                  dense: true,
                                  leading: Icon(
                                    widget.state.covers(ing)
                                        ? Icons.check_circle_outline_rounded
                                        : Icons.circle_outlined,
                                    size: 18,
                                    color: widget.state.covers(ing)
                                        ? colors.forest
                                        : colors.sage,
                                  ),
                                  title: Text(
                                    ing.name,
                                    style: context.textTheme.bodyLarge,
                                  ),
                                  trailing: Text(
                                    qtyText,
                                    style: context.textTheme.labelLarge
                                        ?.copyWith(color: colors.forest),
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    RecipeTools(widget.state, recipe, _servings),
                    // Preparation steps
                    Text(
                      AppStrings.instructionsTitle,
                      style: context.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (var i = 0; i < recipe.steps.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: colors.sageSoft,
                              child: Text(
                                '${i + 1}',
                                style: context.textTheme.labelMedium?.copyWith(
                                  color: colors.forest,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: Text(
                                  recipe.steps[i],
                                  style: context.textTheme.bodyLarge,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MacroPill extends StatelessWidget {
  const _MacroPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadii.buttonRadius,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: context.textTheme.titleMedium?.copyWith(
              color: colors.forest,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(label, style: context.textTheme.bodySmall),
        ],
      ),
    );
  }
}
