import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Displays a bundled recipe photograph with graceful editorial fallback.
class RecipeImage extends StatelessWidget {
  const RecipeImage({
    super.key,
    required this.assetPath,
    required this.semanticLabel,
    this.fit = BoxFit.cover,
    this.photo,
  });

  final String assetPath;
  final String semanticLabel;
  final BoxFit fit;
  final Uint8List? photo;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;

    Widget fallback() {
      return ColoredBox(
        color: colors.sageSoft,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.restaurant_rounded,
                size: 36,
                color: colors.forest.withValues(alpha: 0.7),
              ),
              const SizedBox(height: 6),
              Text(
                semanticLabel,
                style: context.textTheme.labelSmall?.copyWith(
                  color: colors.forest,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    }

    if (photo != null) {
      return Image.memory(
        photo!,
        fit: fit,
        semanticLabel: semanticLabel,
        errorBuilder: (_, _, _) => fallback(),
      );
    }
    if (assetPath.isEmpty) return fallback();
    return Image.asset(
      assetPath,
      fit: fit,
      semanticLabel: semanticLabel,
      errorBuilder: (_, _, _) => fallback(),
    );
  }
}
