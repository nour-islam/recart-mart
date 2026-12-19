import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firestore_service.dart';
import 'listings_service.dart';

class FavoritesService {
  static const String _key = 'favorite_product_ids';

  static final ValueNotifier<Set<String>> favoriteIds =
      ValueNotifier<Set<String>>(<String>{});

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedIds = prefs.getStringList(_key) ?? <String>[];
      favoriteIds.value =
          savedIds.where((id) => ListingsService.findById(id) != null).toSet();
    } catch (_) {
      favoriteIds.value = <String>{};
    }
    final remote = await FirestoreService.fetchWishlist();
    if (remote.isNotEmpty) {
      favoriteIds.value = {...favoriteIds.value, ...remote};
    }
  }

  static bool isFavorite(String productId) {
    return favoriteIds.value.contains(productId);
  }

  static Future<void> toggle(String productId) async {
    final updated = Set<String>.from(favoriteIds.value);

    if (updated.contains(productId)) {
      updated.remove(productId);
    } else {
      updated.add(productId);
    }

    favoriteIds.value = updated;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, updated.toList());
    await FirestoreService.setWishlistItem(
      productId,
      updated.contains(productId),
    );
  }
}
