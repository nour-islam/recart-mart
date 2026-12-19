import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';
import 'firestore_service.dart';
import 'listings_service.dart';

class CartItem {
  final Product product;
  final int quantity;

  const CartItem({required this.product, required this.quantity});

  int get total => product.price * quantity;
}

/// Shopping cart stored locally with shared_preferences, mirroring the
/// [FavoritesService] ValueNotifier pattern. The cart maps product id to
/// quantity, so it survives closing and reopening the app.
class CartService {
  static const String _key = 'cart_items';

  static final ValueNotifier<Map<String, int>> items =
      ValueNotifier<Map<String, int>>(<String, int>{});

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved == null || saved.isEmpty) return;

    try {
      final decoded = jsonDecode(saved) as Map<String, dynamic>;
      items.value = {
        for (final entry in decoded.entries)
          if ((entry.value as num).toInt() > 0 &&
              ListingsService.findById(entry.key) != null)
            entry.key: (entry.value as num).toInt().clamp(1, 10),
      };
    } catch (_) {
      items.value = <String, int>{};
    }
  }

  /// Cart entries resolved against the full catalogue (sample products
  /// plus the user's own listings). Unknown ids are skipped.
  static List<CartItem> get cartItems {
    final result = <CartItem>[];
    items.value.forEach((productId, quantity) {
      final product = ListingsService.findById(productId);
      if (product != null && quantity > 0) {
        result.add(CartItem(product: product, quantity: quantity));
      }
    });
    return result;
  }

  static int get totalItems =>
      cartItems.fold(0, (sum, item) => sum + item.quantity);

  static int get subtotal => cartItems.fold(0, (sum, item) => sum + item.total);

  /// Free delivery for orders of EGP 5,000 or more, otherwise a flat EGP 60.
  static int get deliveryFee => subtotal == 0 || subtotal >= 5000 ? 0 : 60;

  static int get total => subtotal + deliveryFee;

  static int quantityOf(String productId) => items.value[productId] ?? 0;

  static Future<void> add(String productId, {int quantity = 1}) async {
    final updated = Map<String, int>.from(items.value);
    updated[productId] = ((updated[productId] ?? 0) + quantity).clamp(1, 10);
    items.value = updated;
    await _save();
  }

  static Future<void> setQuantity(String productId, int quantity) async {
    final updated = Map<String, int>.from(items.value);
    if (quantity <= 0) {
      updated.remove(productId);
    } else {
      updated[productId] = quantity.clamp(1, 10);
    }
    items.value = updated;
    await _save();
  }

  static Future<void> remove(String productId) => setQuantity(productId, 0);

  static Future<void> clear() async {
    items.value = <String, int>{};
    await _save();
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(items.value));
    await FirestoreService.saveCart(items.value);
  }
}
