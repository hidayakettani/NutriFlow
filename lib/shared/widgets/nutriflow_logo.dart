import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Original minimal botanical sprout logo paired with the NutriFlow wordmark.
class NutriFlowLogo extends StatelessWidget {
  const NutriFlowLogo({
    super.key,
    this.iconSize = 30,
    this.fontSize = 23,
    this.showWordmark = true,
  });

  final double iconSize;
  final double fontSize;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;
    final logoColor = colors.forest;

    return Semantics(
      label: AppStrings.appName,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CustomPaint(
            size: Size(iconSize, iconSize * 0.92),
            painter: _SproutLogoPainter(
              primaryColor: logoColor,
              accentColor: colors.sage,
            ),
          ),
          if (showWordmark) ...[
            const SizedBox(width: 9),
            Text(
              AppStrings.appName,
              style: TextStyle(
                fontFamily: AppTypography.displayFontFamily,
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                fontVariations: const [FontVariation('wght', 700)],
                color: logoColor,
                letterSpacing: -0.4,
                height: 1.0,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Custom vector drawing of a minimal botanical sprout with two symmetric leaves.
class _SproutLogoPainter extends CustomPainter {
  const _SproutLogoPainter({
    required this.primaryColor,
    required this.accentColor,
  });

  final Color primaryColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final stemPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill;

    final veinPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.032
      ..strokeCap = StrokeCap.round;

    // Gentle central curved stem
    final stemPath = Path()
      ..moveTo(w * 0.50, h * 0.94)
      ..quadraticBezierTo(w * 0.50, h * 0.60, w * 0.50, h * 0.34);
    canvas.drawPath(stemPath, stemPaint);

    // Left botanical leaf
    final leftLeaf = Path()
      ..moveTo(w * 0.49, h * 0.62)
      ..cubicTo(w * 0.16, h * 0.56, w * 0.06, h * 0.28, w * 0.11, h * 0.16)
      ..cubicTo(w * 0.31, h * 0.14, w * 0.48, h * 0.31, w * 0.49, h * 0.62)
      ..close();
    canvas.drawPath(leftLeaf, fillPaint);

    // Right botanical leaf (slightly taller for natural movement)
    final rightLeaf = Path()
      ..moveTo(w * 0.51, h * 0.54)
      ..cubicTo(w * 0.52, h * 0.22, w * 0.69, h * 0.05, w * 0.90, h * 0.08)
      ..cubicTo(w * 0.94, h * 0.25, w * 0.80, h * 0.50, w * 0.51, h * 0.54)
      ..close();
    canvas.drawPath(rightLeaf, fillPaint);

    // Subtle delicate leaf veins
    final leftVein = Path()
      ..moveTo(w * 0.44, h * 0.54)
      ..quadraticBezierTo(w * 0.29, h * 0.40, w * 0.20, h * 0.25);
    canvas.drawPath(leftVein, veinPaint);

    final rightVein = Path()
      ..moveTo(w * 0.56, h * 0.46)
      ..quadraticBezierTo(w * 0.70, h * 0.32, w * 0.82, h * 0.17);
    canvas.drawPath(rightVein, veinPaint);
  }

  @override
  bool shouldRepaint(covariant _SproutLogoPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor;
  }
}
