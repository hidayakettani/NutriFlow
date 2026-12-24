import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Honest editorial banner marking preview screens and local demo datasets.
class PreviewBanner extends StatelessWidget {
  const PreviewBanner({
    super.key,
    this.message = AppStrings.previewDisclaimer,
    this.badgeLabel = AppStrings.previewBadge,
  });

  final String message;
  final String badgeLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.sageSoft.withValues(alpha: 0.72),
        borderRadius: AppRadii.buttonRadius,
        border: Border.all(color: colors.sage.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: colors.forest),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.textPrimary,
                  height: 1.4,
                ),
                children: [
                  TextSpan(
                    text: '$badgeLabel · ',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: colors.forest,
                    ),
                  ),
                  TextSpan(text: message),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
