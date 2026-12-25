/// Supported cuisine classifications for NutriFlow recipes.
enum CuisineType {
  argentina('Argentina'),
  asiatica('Asiática'),
  japonesa('Japonesa'),
  coreana('Coreana'),
  china('China'),
  tailandesa('Tailandesa'),
  espanola('Española'),
  mediterranea('Mediterránea'),
  batidos('Batidos');

  const CuisineType(this.label);

  /// User-facing Spanish display label.
  final String label;

  /// Returns true when this cuisine matches [filter], treating [asiatica]
  /// as an umbrella for Japanese, Korean, Chinese, and Thai dishes.
  bool matches(CuisineType filter) {
    if (this == filter) return true;
    if (filter == CuisineType.asiatica) {
      return this == CuisineType.japonesa ||
          this == CuisineType.coreana ||
          this == CuisineType.china ||
          this == CuisineType.tailandesa;
    }
    return false;
  }
}
