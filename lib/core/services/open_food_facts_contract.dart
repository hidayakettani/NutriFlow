/// Contract prepared for future Open Food Facts barcode & product image lookup.
///
/// No external HTTP calls are performed in the current frontend prototype phase.
class ExternalProductInfo {
  const ExternalProductInfo({
    required this.barcode,
    required this.productName,
    this.brand,
    this.imageUrl,
    this.nutritionGrade,
  });

  final String barcode;
  final String productName;
  final String? brand;
  final String? imageUrl;
  final String? nutritionGrade;
}

/// Abstract gateway isolating future Open Food Facts API integration.
abstract interface class OpenFoodFactsService {
  /// Looks up a packaged food product by its EAN/UPC barcode.
  Future<ExternalProductInfo?> fetchProductByBarcode(String barcode);
}

/// Placeholder no-op implementation used while offline/demo mode is active.
class StubOpenFoodFactsService implements OpenFoodFactsService {
  const StubOpenFoodFactsService();

  @override
  Future<ExternalProductInfo?> fetchProductByBarcode(String barcode) async {
    return null;
  }
}
