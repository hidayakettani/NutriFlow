/// Application-wide constants shared across NutriFlow.
abstract final class AppConstants {
  /// Display name of the application.
  static const String appName = 'NutriFlow';

  /// Default editable local demo profile name.
  static const String defaultProfileName = 'Pau';

  /// App semantic version label shown in settings.
  static const String appVersion = '0.2.0 (Vista previa)';

  /// Minimum calories target accepted in the local demo editor.
  static const int minCalorieTarget = 1000;

  /// Maximum calories target accepted in the local demo editor.
  static const int maxCalorieTarget = 4500;

  /// Breakpoints for responsive layouts (logical pixels).
  static const double mobileBreakpoint = 640;
  static const double tabletBreakpoint = 1024;
  static const double desktopMaxWidth = 1280;
}
