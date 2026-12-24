import 'package:material_ui/material_ui.dart';

import '../../../../app/app_state.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/nutrition_badge.dart';
import '../../../../shared/widgets/preview_banner.dart';

/// Preview screen outlining a Sunday batch-cooking workflow with sample steps.
class BatchCookingPage extends StatelessWidget {
  const BatchCookingPage({super.key, required this.state});

  final NutriFlowState state;

  static const _steps = <(String, String, String, IconData)>[
    (
      '1. Bases y granos',
      '40 min',
      'Cociná arroz jazmín, arroz integral y horneá gajos de batata en paralelo.',
      Icons.rice_bowl_outlined,
    ),
    (
      '2. Proteínas principales',
      '35 min',
      'Prepará pollo al chimichurri y milanesas al horno para tener almuerzos listos.',
      Icons.restaurant_outlined,
    ),
    (
      '3. Salsas y vegetales',
      '20 min',
      'Lavá y cortá pepino, repollo morado, zanahoria y armá tu chimichurri semanal.',
      Icons.eco_outlined,
    ),
    (
      '4. Conservación y porciones',
      '15 min',
      'Guardá en recipientes herméticos etiquetados para 3–4 días de heladera.',
      Icons.inventory_2_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppConstants.desktopMaxWidth),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  AppStrings.batchCookingTitle,
                  style: context.textTheme.headlineLarge,
                ),
                NutritionBadge(
                  label: AppStrings.previewBadge,
                  icon: Icons.kitchen_outlined,
                  backgroundColor: colors.sageSoft,
                  foregroundColor: colors.forest,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(AppStrings.batchCookingSubtitle, style: context.textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.md),
            const PreviewBanner(
              message:
                  'Vista previa del planificador de cocción en tandas. La optimización automática se sumará en una etapa futura.',
            ),
            const SizedBox(height: AppSpacing.lg),

            for (final (title, duration, desc, icon) in _steps)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadii.cardRadius,
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: colors.sageSoft,
                      child: Icon(icon, color: colors.forest),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(title, style: context.textTheme.titleMedium),
                              ),
                              NutritionBadge(
                                label: duration,
                                backgroundColor: colors.peach,
                                foregroundColor: colors.onPeach,
                                compact: true,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(desc, style: context.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
