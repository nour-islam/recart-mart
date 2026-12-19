import 'package:flutter/material.dart';

import '../data/product_images.dart';

class Product {
  final String id;
  final String name;
  final String condition;
  final String category;
  final int price;
  final int oldPrice;
  final double rating;
  final int reviews;
  final IconData icon;
  final Color color;
  final String description;
  final String conditionNote;
  final String sellerName;
  final double sellerRating;
  final int sellerSales;
  final String? imageUrl;
  final String? sellerId;

  const Product({
    required this.id,
    required this.name,
    required this.condition,
    required this.category,
    required this.price,
    required this.oldPrice,
    required this.rating,
    required this.reviews,
    required this.icon,
    required this.color,
    required this.description,
    required this.conditionNote,
    required this.sellerName,
    required this.sellerRating,
    required this.sellerSales,
    this.imageUrl,
    this.sellerId,
  });

  /// Photo to show everywhere: the stored [imageUrl] when present,
  /// otherwise the deterministic catalogue photo for this product
  /// (Firestore documents seeded before photos existed have no
  /// imageUrl yet, and they must still show a real photo).
  String get displayImageUrl {
    final url = imageUrl?.trim() ?? '';
    if (url.isNotEmpty) return url;
    return productImageUrlFor(id: id, name: name, category: category);
  }

  int get discountPercent {
    if (oldPrice <= price) return 0;
    return (((oldPrice - price) / oldPrice) * 100).round();
  }
}
