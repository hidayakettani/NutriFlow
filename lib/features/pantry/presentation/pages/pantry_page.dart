import 'package:material_ui/material_ui.dart';

import '../../../../app/app_state.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/nutrition_badge.dart';
import '../../../../shared/widgets/preview_banner.dart';

/// Preview screen for managing household pantry stock and future Open Food Facts
/// barcode/image integration.
class PantryPage extends StatelessWidget {
  const PantryPage({super.key, required this.state});

  final NutriFlowState state;

  static const _demoStock = <(String, String, String, double)>[
    ('Arroz jazmín', 'Almacén', '600 g disponibles', 0.75),
    ('Miel pura', 'Almacén', '280 g disponibles', 0.65),
    ('Salsa de soja', 'Almacén', '210 ml disponibles', 0.55),
    ('Avena arrollada', 'Almacén', '450 g disponibles', 0.8),
    ('Aceite de oliva virgen extra', 'Almacén', '500 ml disponibles', 0.7),
    ('Canela y comino', 'Especias', 'Frascos completos', 0.9),
    ('Semillas de sésamo', 'Almacén', '120 g disponibles', 0.5),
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
                  AppStrings.pantryTitle,
                  style: context.textTheme.headlineLarge,
                ),
                NutritionBadge(
                  label: AppStrings.previewBadge,
                  icon: Icons.visibility_outlined,
                  backgroundColor: colors.sageSoft,
                  foregroundColor: colors.forest,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(AppStrings.pantrySubtitle, style: context.textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.md),
            const PreviewBanner(),
            const SizedBox(height: AppSpacing.lg),

            // Future Open Food Facts architecture card
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.peach.withValues(alpha: 0.65),
                borderRadius: AppRadii.cardRadius,
                border: Border.all(color: colors.terracotta.withValues(alpha: 0.28)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.qr_code_scanner_rounded, color: colors.terracotta, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.pantryFutureCardTitle,
                          style: context.textTheme.titleMedium?.copyWith(
                            color: colors.onPeach,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppStrings.pantryFutureCardBody,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            for (final (name, category, stockLabel, level) in _demoStock)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadii.cardRadius,
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(name, style: context.textTheme.titleMedium),
                        ),
                        NutritionBadge(
                          label: category,
                          backgroundColor: colors.sageSoft,
                          foregroundColor: colors.forest,
                          compact: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(stockLabel, style: context.textTheme.bodySmall),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: AppRadii.pillRadius,
                      child: LinearProgressIndicator(
                        value: level,
                        minHeight: 6,
                        backgroundColor: colors.surfaceMuted,
                        valueColor: AlwaysStoppedAnimation<Color>(colors.forest),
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
