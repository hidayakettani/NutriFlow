/// Numeric formatting helpers using Argentine Spanish conventions
/// (period thousands separator, e.g., `1.860 kcal`).
abstract final class NumberFormatter {
  /// Formats an integer with period thousands separators (e.g. `1860` -> `"1.860"`).
  static String formatThousands(num value) {
    final rounded = value.round();
    final negative = rounded < 0;
    final digits = rounded.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final positionFromRight = digits.length - i;
      buffer.write(digits[i]);
      if (positionFromRight > 1 && positionFromRight % 3 == 1) {
        buffer.write('.');
      }
    }
    return negative ? '-${buffer.toString()}' : buffer.toString();
  }

  /// Formats a quantity cleanly without trailing `.0` (e.g. `1.0` -> `"1"`, `0.5` -> `"0,5"`).
  static String formatQuantity(double value) {
    if ((value - value.roundToDouble()).abs() < 0.01) {
      return value.round().toString();
    }
    final formatted = value.toStringAsFixed(1).replaceAll('.', ',');
    return formatted.endsWith(',0') ? formatted.substring(0, formatted.length - 2) : formatted;
  }

  /// Strips Spanish diacritics and lowercases text for accent-insensitive search.
  static String normalizeForSearch(String input) {
    const replacements = {
      'á': 'a',
      'é': 'e',
      'í': 'i',
      'ó': 'o',
      'ú': 'u',
      'ü': 'u',
      'ñ': 'n',
    };
    final lower = input.toLowerCase().trim();
    final buffer = StringBuffer();
    for (final rune in lower.runes) {
      final char = String.fromCharCode(rune);
      buffer.write(replacements[char] ?? char);
    }
    return buffer.toString();
  }
}
