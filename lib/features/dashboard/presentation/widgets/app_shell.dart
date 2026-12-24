import 'package:material_ui/material_ui.dart';

import '../../../../app/app_state.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/nutriflow_logo.dart';
import '../../../batch_cooking/presentation/pages/batch_cooking_page.dart';
import '../../../meal_planner/presentation/pages/weekly_dashboard_page.dart';
import '../../../nutrition/presentation/pages/nutrition_page.dart';
import '../../../pantry/presentation/pages/pantry_page.dart';
import '../../../recipes/presentation/pages/recipes_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../../shopping_list/presentation/pages/shopping_list_page.dart';
import '../pages/favorites_preview_page.dart';
import '../pages/history_preview_page.dart';
import 'user_menu_sheet.dart';

/// Adaptive root shell rendering the desktop horizontal navigation bar on wide
/// viewports and a clean bottom navigation bar on mobile/compact screens.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.state});

  final NutriFlowState state;

  int _selectedBottomIndex(AppDestination destination) {
    return switch (destination) {
      AppDestination.week => 0,
      AppDestination.recipes => 1,
      AppDestination.shopping => 2,
      AppDestination.pantry => 3,
      _ => 0,
    };
  }

  AppDestination _destinationFromIndex(int index) {
    return switch (index) {
      0 => AppDestination.week,
      1 => AppDestination.recipes,
      2 => AppDestination.shopping,
      3 => AppDestination.pantry,
      _ => AppDestination.week,
    };
  }

  Widget _buildActivePage() {
    return switch (state.destination) {
      AppDestination.week => WeeklyDashboardPage(state: state),
      AppDestination.recipes => RecipesPage(state: state),
      AppDestination.shopping => ShoppingListPage(state: state),
      AppDestination.pantry => PantryPage(state: state),
      AppDestination.nutrition => NutritionPage(state: state),
      AppDestination.batchCooking => BatchCookingPage(state: state),
      AppDestination.history => HistoryPreviewPage(state: state),
      AppDestination.favorites => FavoritesPreviewPage(state: state),
      AppDestination.settings => SettingsPage(state: state),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;

    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop =
                constraints.maxWidth >= AppConstants.tabletBreakpoint;

            return Scaffold(
              backgroundColor: colors.background,
              appBar: isDesktop
                  ? null
                  : AppBar(
                      backgroundColor: colors.background,
                      titleSpacing: 18,
                      title: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => state.navigateTo(AppDestination.week),
                        child: const NutriFlowLogo(iconSize: 25, fontSize: 20),
                      ),
                      actions: [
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
                            size: 21,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 16, left: 4),
                          child: ProfileAvatarButton(state: state, size: 36),
                        ),
                      ],
                    ),
              body: Column(
                children: [
                  if (isDesktop) DesktopTopNavBar(state: state),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: KeyedSubtree(
                        key: ValueKey(state.destination),
                        child: _buildActivePage(),
                      ),
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: isDesktop
                  ? null
                  : DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.surface,
                        border: Border(
                          top: BorderSide(color: colors.border.withValues(alpha: 0.7)),
                        ),
                      ),
                      child: NavigationBar(
                        selectedIndex: _selectedBottomIndex(state.destination),
                        onDestinationSelected: (index) =>
                            state.navigateTo(_destinationFromIndex(index)),
                        destinations: const [
                          NavigationDestination(
                            icon: Icon(Icons.calendar_today_outlined),
                            selectedIcon: Icon(Icons.calendar_today_rounded),
                            label: AppStrings.navWeekShort,
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.restaurant_outlined),
                            selectedIcon: Icon(Icons.restaurant_rounded),
                            label: AppStrings.navRecipes,
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.shopping_cart_outlined),
                            selectedIcon: Icon(Icons.shopping_cart_rounded),
                            label: AppStrings.navShopping,
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.inventory_2_outlined),
                            selectedIcon: Icon(Icons.inventory_2_rounded),
                            label: AppStrings.navPantry,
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
}
