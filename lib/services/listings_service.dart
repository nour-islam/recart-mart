import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/products_data.dart';
import '../models/product.dart';

/// Products added by the current user from the Sell screen.
///
/// They are stored locally with shared_preferences (same pattern as
/// [FavoritesService]) until Firebase is connected. User listings are
/// merged with the sample catalogue so they show up on Home, in the
/// filtered Products screen, in the Wishlist and in the Cart.
class ListingsService {
  static const String _key = 'user_listings';

  static final ValueNotifier<List<Product>> userProducts =
      ValueNotifier<List<Product>>(<Product>[]);

  /// Sample products plus everything the user listed for sale.
  static List<Product> get allProducts => [
    ...userProducts.value,
    ...sampleProducts,
  ];

  static Product? findById(String productId) {
    for (final product in allProducts) {
      if (product.id == productId) return product;
    }
    return null;
  }

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved == null || saved.isEmpty) return;

    try {
      final decoded = jsonDecode(saved) as List<dynamic>;
      userProducts.value =
          decoded
              .map((item) => _productFromJson(item as Map<String, dynamic>))
              .toList();
    } catch (_) {
      // Ignore corrupted local data instead of crashing the app.
      userProducts.value = <Product>[];
    }
  }

  static Future<void> addListing({
    required String name,
    required String condition,
    required String category,
    required int price,
    required int oldPrice,
    required String description,
    required String sellerName,
  }) async {
    final product = Product(
      id: 'user-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      condition: condition,
      category: category,
      price: price,
      oldPrice: oldPrice > price ? oldPrice : price,
      rating: 0,
      reviews: 0,
      icon: iconForCategory(category),
      color: colorForCondition(condition),
      description: description,
      conditionNote: conditionNoteFor(condition),
      sellerName: sellerName,
      sellerRating: 0,
      sellerSales: 0,
    );

    userProducts.value = [product, ...userProducts.value];
    await _save();
  }

  static Future<void> removeListing(String productId) async {
    userProducts.value =
        userProducts.value.where((p) => p.id != productId).toList();
    await _save();
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(userProducts.value.map(_productToJson).toList());
    await prefs.setString(_key, encoded);
  }

  static Map<String, dynamic> _productToJson(Product product) {
    return {
      'id': product.id,
      'name': product.name,
      'condition': product.condition,
      'category': product.category,
      'price': product.price,
      'oldPrice': product.oldPrice,
      'description': product.description,
      'sellerName': product.sellerName,
    };
  }

  static Product _productFromJson(Map<String, dynamic> json) {
    final condition = json['condition'] as String? ?? 'Used';
    final category = json['category'] as String? ?? 'Electronics';
    final price = (json['price'] as num?)?.toInt() ?? 0;
    final oldPrice = (json['oldPrice'] as num?)?.toInt() ?? price;

    return Product(
      id: json['id'] as String? ?? 'user-unknown',
      name: json['name'] as String? ?? 'Product',
      condition: condition,
      category: category,
      price: price,
      oldPrice: oldPrice > price ? oldPrice : price,
      rating: 0,
      reviews: 0,
      icon: iconForCategory(category),
      color: colorForCondition(condition),
      description: json['description'] as String? ?? '',
      conditionNote: conditionNoteFor(condition),
      sellerName: json['sellerName'] as String? ?? 'Me',
      sellerRating: 0,
      sellerSales: 0,
    );
  }

  static IconData iconForCategory(String category) {
    switch (category) {
      case 'Electronics':
        return Icons.laptop_mac;
      case 'Fashion':
        return Icons.checkroom;
      case 'Home & Furniture':
        return Icons.chair_outlined;
      case 'Appliances':
        return Icons.local_laundry_service_outlined;
      case 'Mobiles':
        return Icons.smartphone;
      case 'Accessories':
        return Icons.headphones;
      case 'Sports':
        return Icons.sports_basketball;
      case 'Beauty & Care':
        return Icons.spa_outlined;
      default:
        return Icons.shopping_bag_outlined;
    }
  }

  static Color colorForCondition(String condition) {
    switch (condition) {
      case 'New':
        return const Color(0xFF0B1F44);
      case 'Used':
        return const Color(0xFFF57C00);
      case 'Refurbished':
      case 'Recycled':
        return const Color(0xFF22C55E);
      default:
        return const Color(0xFF0B1F44);
    }
  }

  static String conditionNoteFor(String condition) {
    switch (condition) {
      case 'New':
        return 'Brand new and sealed with official warranty.';
      case 'Refurbished':
        return 'Professionally refurbished, tested and certified with warranty.';
      case 'Recycled':
        return 'Made from recycled materials to reduce waste.';
      case 'Used':
      default:
        return 'Used product sold in its current condition.';
    }
  }
}
