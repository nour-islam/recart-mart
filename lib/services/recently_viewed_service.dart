import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';
import 'listings_service.dart';

/// The last products the customer opened, most recent first,
/// stored locally with shared_preferences (ValueNotifier pattern).
class RecentlyViewedService {
  static const String _key = 'recently_viewed_product_ids';
  static const int maxItems = 10;

  static final ValueNotifier<List<String>> productIds =
      ValueNotifier<List<String>>(<String>[]);

  /// Viewed products resolved against the catalogue; ids that no
  /// longer exist (e.g. a deleted listing) are skipped.
  static List<Product> get products {
    final result = <Product>[];
    for (final id in productIds.value) {
      final product = ListingsService.findById(id);
      if (product != null) result.add(product);
    }
    return result;
  }

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_key) ?? <String>[];
      productIds.value = saved.take(maxItems).toList();
    } catch (_) {
      productIds.value = <String>[];
    }
  }

  /// Records a product view: moves it to the front, de-duplicated,
  /// keeping only the [maxItems] most recent.
  static Future<void> record(String productId) async {
    final updated =
        [
          productId,
          ...productIds.value.where((id) => id != productId),
        ].take(maxItems).toList();
    productIds.value = updated;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key, updated);
    } catch (_) {
      // Viewing a product must never fail because saving did.
    }
  }

  static Future<void> clear() async {
    productIds.value = <String>[];
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (_) {
      // The in-memory list is already cleared.
    }
  }
}
