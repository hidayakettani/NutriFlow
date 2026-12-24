import 'package:material_ui/material_ui.dart';

import '../../../../app/app_state.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/nutriflow_logo.dart';

/// Modal bottom sheet / dialog exposing profile controls and secondary sections.
Future<void> showUserMenuSheet(BuildContext context, NutriFlowState state) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      return AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          final colors = context.nfColors;
          final items = <(AppDestination, String, IconData)>[
            (AppDestination.nutrition, AppStrings.navNutrition, Icons.pie_chart_outline_rounded),
            (AppDestination.batchCooking, AppStrings.navBatchCooking, Icons.kitchen_outlined),
            (AppDestination.history, AppStrings.navHistory, Icons.history_rounded),
            (AppDestination.favorites, AppStrings.navFavorites, Icons.favorite_border_rounded),
            (AppDestination.settings, AppStrings.navSettings, Icons.settings_outlined),
          ];

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: colors.terracotta,
                        child: Text(
                          state.profileInitial,
                          style: context.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(state.profileName, style: context.textTheme.titleMedium),
                            Text(
                              AppStrings.localProfileLabel,
                              style: context.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: state.isDarkMode
                            ? AppStrings.lightMode
                            : AppStrings.darkMode,
                        onPressed: state.toggleThemeMode,
                        icon: Icon(
                          state.isDarkMode
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Divider(color: colors.divider.withValues(alpha: 0.7)),
                  const SizedBox(height: AppSpacing.xs),
                  for (final (destination, label, icon) in items)
                    ListTile(
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadii.buttonRadius,
                      ),
                      selected: state.destination == destination,
                      selectedTileColor: colors.sageSoft,
                      leading: Icon(
                        icon,
                        color: state.destination == destination
                            ? colors.forest
                            : colors.textSecondary,
                      ),
                      title: Text(
                        label,
                        style: context.textTheme.labelLarge?.copyWith(
                          color: state.destination == destination
                              ? colors.forest
                              : colors.textPrimary,
                        ),
                      ),
                      trailing: destination == AppDestination.favorites
                          ? Text(
                              '${state.favoriteRecipes.length}',
                              style: context.textTheme.labelMedium?.copyWith(
                                color: colors.textSecondary,
                              ),
                            )
                          : Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        state.navigateTo(destination);
                      },
                    ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

/// Shared terracotta profile avatar button.
class ProfileAvatarButton extends StatelessWidget {
  const ProfileAvatarButton({
    super.key,
    required this.state,
    this.size = 40,
  });

  final NutriFlowState state;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;

    return Tooltip(
      message: '${state.profileName} · ${AppStrings.navSettings}',
      child: Material(
        color: colors.terracotta,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => showUserMenuSheet(context, state),
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: Text(
                state.profileInitial,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: size * 0.44,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Horizontal desktop navigation bar matching the approved cookbook mockup.
class DesktopTopNavBar extends StatelessWidget {
  const DesktopTopNavBar({super.key, required this.state});

  final NutriFlowState state;

  static const _primaryTabs = <(AppDestination, String, IconData)>[
    (AppDestination.week, AppStrings.navWeek, Icons.calendar_today_outlined),
    (AppDestination.recipes, AppStrings.navRecipes, Icons.restaurant_outlined),
    (AppDestination.shopping, AppStrings.navShopping, Icons.shopping_cart_outlined),
    (AppDestination.pantry, AppStrings.navPantry, Icons.inventory_2_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(bottom: BorderSide(color: colors.divider.withValues(alpha: 0.55))),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppConstants.desktopMaxWidth),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            child: Row(
              children: [
                InkWell(
                  borderRadius: AppRadii.buttonRadius,
                  onTap: () => state.navigateTo(AppDestination.week),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    child: NutriFlowLogo(iconSize: 30, fontSize: 23),
                  ),
                ),
                const Spacer(),
                Flexible(
                  flex: 6,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final (dest, label, icon) in _primaryTabs)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: _NavPillButton(
                              label: label,
                              icon: icon,
                              selected: state.destination == dest,
                              onTap: () => state.navigateTo(dest),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: state.isDarkMode
                      ? AppStrings.lightMode
                      : AppStrings.darkMode,
                  onPressed: state.toggleThemeMode,
                  icon: Icon(
                    state.isDarkMode
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(width: 8),
                ProfileAvatarButton(state: state, size: 42),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavPillButton extends StatelessWidget {
  const _NavPillButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: selected ? colors.sageSoft : Colors.transparent,
        borderRadius: AppRadii.buttonRadius,
      ),
      child: InkWell(
        borderRadius: AppRadii.buttonRadius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? colors.forest : colors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: context.textTheme.labelLarge?.copyWith(
                  color: selected ? colors.forest : colors.textPrimary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
