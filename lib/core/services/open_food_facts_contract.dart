import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../features/recipes/domain/entities/recipe.dart';

/// Explicit queries only. Never send the recipe, profile or shopping list.
class OpenFoodFactsService {
  static const stores = ['Mercadona', 'Lidl', 'DIA', 'Carrefour'];
  static final _cache = <Uri, List<FoodLabel>>{};
  static DateTime? _lastSearch;
  static String clean(dynamic value) =>
      (value is List ? value.join(', ') : value?.toString() ?? '')
          .replaceAll('xx:', '')
          .trim();

  static FoodLabel? parse(Map p) {
    final title = clean(p['product_name_es']).isEmpty
        ? clean(p['product_name'])
        : clean(p['product_name_es']);
    if (title.isEmpty || p['obsolete'] == true) return null;
    final code = clean(p['code']);
    final brand = clean(p['brands']);
    final n = p['nutriments'];
    final values = <double>[];
    if (n is Map) {
      for (final k in ['energy-kcal', 'proteins', 'carbohydrates', 'fat']) {
        final v = double.tryParse(clean(n['${k}_100g']));
        if (v == null ||
            !v.isFinite ||
            v < 0 ||
            v > (values.isEmpty ? 950 : 100)) {
          values.clear();
          break;
        }
        values.add(v);
      }
    }
    final url = Uri.tryParse(
      clean(p['image_front_small_url'] ?? p['image_front_url']),
    );
    final liquid =
        clean(p['nutrition_data_per']) == '100ml' ||
        RegExp(r'\d\s*(ml|cl|l)\b')
            .hasMatch(clean(p['quantity']).toLowerCase());
    return FoodLabel(
      [title, if (brand.isNotEmpty) brand].join(' · '),
      values,
      unit: liquid ? 'ml' : 'g',
      code: code,
      image:
          url != null &&
              url.scheme == 'https' &&
              url.host == 'images.openfoodfacts.org'
          ? url.toString()
          : '',
      stores: clean(p['stores']),
    );
  }

  static Future<List<FoodLabel>> search(String input, String? store) async {
    final q = input
        .replaceAll(RegExp('[^a-zA-Z0-9áéíóúÁÉÍÓÚüÜñÑ ]'), ' ')
        .trim();
    if (q.length < 2) throw const FormatException();
    final barcode = RegExp(r'^\d{8,14}$').hasMatch(q);
    final uri = barcode
        ? Uri.https('world.openfoodfacts.org', '/api/v2/product/$q.json', {
            'fields': 'code,product_name,product_name_es,brands,nutriments,quantity,nutrition_data_per,image_front_small_url,stores',
          })
        : Uri.https('search.openfoodfacts.org', '/search', {
            'q':
                '$q AND countries:"en:spain"${store == null ? '' : ' AND stores:${store.toLowerCase()}'}',
            'langs': 'es',
            'page_size': '12',
          });
    if (_cache.containsKey(uri)) return _cache[uri]!;
    if (!barcode) {
      final now = DateTime.now();
      if (_lastSearch != null && now.difference(_lastSearch!).inSeconds < 6) {
        throw const FormatException('wait');
      }
      _lastSearch = now;
    }
    final response = await http
        .get(
          uri,
          headers: {
            if (!kIsWeb)
              'User-Agent':
                  'NutriFlow/1.0 (github.com/hidayakettani/NutriFlow)',
          },
        )
        .timeout(const Duration(seconds: 15));
    if (barcode && response.statusCode == 404) return [];
    if (response.statusCode != 200) throw const FormatException();
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    final List entries = barcode ? [data['product']] : data['hits'];
    final result = entries
        .whereType<Map>()
        .map(parse)
        .whereType<FoodLabel>()
        .toList();
    if (_cache.length >= 20) _cache.remove(_cache.keys.first);
    return _cache[uri] = result;
  }
}
