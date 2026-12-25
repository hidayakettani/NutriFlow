import '../../../../shared/widgets/cloud_account.dart';

import 'package:material_ui/material_ui.dart';

import '../../../../app/app_state.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../meal_planner/presentation/widgets/daily_nutrition_banner.dart';

/// Settings screen with editable local demo profile name, theme toggle,
/// editable nutrition target references, and prototype metadata.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.state});

  final NutriFlowState state;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.state.profileName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;
    final state = widget.state;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
          children: [
            Text(
              AppStrings.settingsTitle,
              style: context.textTheme.headlineLarge,
            ),
            const SizedBox(height: 6),
            Text(
              AppStrings.settingsSubtitle,
              style: context.textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            if (state.library != null) CloudAccount(state: state),
            const SizedBox(height: AppSpacing.lg),

            // Profile display name
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadii.cardRadius,
                border: Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.localProfileLabel,
                    style: context.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: AppStrings.profileNameLabel,
                            helperText: AppStrings.profileNameHelper,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton(
                        onPressed: () {
                          state.updateProfileName(_nameController.text);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(AppStrings.sessionOnlyNotice),
                            ),
                          );
                        },
                        child: const Text(AppStrings.save),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Appearance toggle
            Material(
              color: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: AppRadii.cardRadius,
                side: BorderSide(color: colors.border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    AppStrings.darkMode,
                    style: context.textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    state.isDarkMode
                        ? AppStrings.darkMode
                        : AppStrings.lightMode,
                    style: context.textTheme.bodySmall,
                  ),
                  value: state.isDarkMode,
                  onChanged: (_) => state.toggleThemeMode(),
                  secondary: Icon(
                    state.isDarkMode
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    color: colors.forest,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Editable demo targets
            Material(
              color: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: AppRadii.cardRadius,
                side: BorderSide(color: colors.border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.flag_outlined, color: colors.forest),
                  title: Text(
                    AppStrings.targetsSection,
                    style: context.textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    '${NumberFormatter.formatThousands(state.targets.calories)} kcal · '
                    '${state.targets.proteinGrams} g P · '
                    '${state.targets.carbsGrams} g C · '
                    '${state.targets.fatGrams} g G',
                    style: context.textTheme.bodyMedium,
                  ),
                  trailing: TextButton(
                    onPressed: () => showEditTargetsDialog(
                      context,
                      current: state.targets,
                      onSave: state.updateTargets,
                    ),
                    child: const Text(AppStrings.editTarget),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // About
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadii.cardRadius,
                border: Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.aboutSection,
                    style: context.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppStrings.aboutBody,
                    style: context.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${AppConstants.appName} · ${AppConstants.appVersion}',
                    style: context.textTheme.labelSmall,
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
