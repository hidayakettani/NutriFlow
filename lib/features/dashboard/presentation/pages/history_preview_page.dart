import 'package:material_ui/material_ui.dart';

import '../../../../app/app_state.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/nutrition_badge.dart';
import '../../../../shared/widgets/preview_banner.dart';

/// Preview screen showing sample recently cooked menus.
class HistoryPreviewPage extends StatelessWidget {
  const HistoryPreviewPage({super.key, required this.state});

  final NutriFlowState state;

  static const _sampleHistory = <(String, String, String)>[
    ('Semana pasada', 'Salmón teriyaki, Milanesa de pollo, Tortilla española', '5 días registrados'),
    ('Hace 2 semanas', 'Bibimbap, Pollo al chimichurri, Gazpacho andaluz', '6 días registrados'),
    ('Hace 3 semanas', 'Pad thai de pollo, Empanadas argentinas, Pastel de papa', '4 días registrados'),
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
                Text(AppStrings.historyTitle, style: context.textTheme.headlineLarge),
                NutritionBadge(
                  label: AppStrings.previewBadge,
                  icon: Icons.history_rounded,
                  backgroundColor: colors.sageSoft,
                  foregroundColor: colors.forest,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(AppStrings.historySubtitle, style: context.textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.md),
            const PreviewBanner(),
            const SizedBox(height: AppSpacing.lg),

            for (final (period, summary, badge) in _sampleHistory)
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
                    Icon(Icons.calendar_view_week_rounded, color: colors.terracotta),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(period, style: context.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(summary, style: context.textTheme.bodyMedium),
                          const SizedBox(height: 8),
                          NutritionBadge(
                            label: badge,
                            backgroundColor: colors.sageSoft,
                            foregroundColor: colors.forest,
                            compact: true,
                          ),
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
