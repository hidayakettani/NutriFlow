part of 'app_state.dart';

class PantryStock {
  const PantryStock(this.name, this.quantity, this.unit);
  final String name, unit;
  final double quantity;
  static const units = ['g', 'kg', 'ml', 'l', 'u', 'hojas'];
  static String keyFor(String name, String unit) =>
      '${NumberFormatter.normalizeForSearch(name)}|${const {'kg': 'g', 'l': 'ml'}[unit] ?? unit}';
  String get key => keyFor(name, unit);
  double get baseAmount => quantity * (unit == 'kg' || unit == 'l' ? 1000 : 1);
  Map<String, Object> encode() => {
    'name': name,
    'amount': quantity,
    'unit': unit,
  };
}
