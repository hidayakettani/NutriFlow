import 'package:material_ui/material_ui.dart';

/// Daily meal categories shown in the planner and recipe catalog.
enum MealCategory {
  desayuno('Desayuno', Icons.wb_twilight_rounded),
  almuerzo('Almuerzo', Icons.ramen_dining_rounded),
  merienda('Merienda', Icons.coffee_rounded),
  cena('Cena', Icons.dark_mode_outlined);

  const MealCategory(this.label, this.icon);

  /// User-facing Spanish display label.
  final String label;

  /// Material icon matching the cookbook visual tone.
  final IconData icon;
}
