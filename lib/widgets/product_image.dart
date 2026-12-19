import 'package:flutter/material.dart';

import '../models/product.dart';

/// A real product photo with a graceful icon-tile fallback.
///
/// Shows [Product.displayImageUrl] (the Firestore `imageUrl`, or the
/// deterministic catalogue photo when the document has none yet).
/// While loading — and if the photo ever fails — the familiar
/// condition-coloured icon tile shows instead, so there is never a
/// broken-image box anywhere in the app.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.product,
    this.width,
    this.height,
    this.borderRadius = 14,
    this.iconSize = 42,
  });

  final Product product;
  final double? width;
  final double? height;
  final double borderRadius;
  final double iconSize;

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      color: product.color.withValues(alpha: 0.12),
      alignment: Alignment.center,
      child: Icon(product.icon, size: iconSize, color: product.color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        product.displayImageUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _fallback();
        },
        errorBuilder: (context, error, stackTrace) => _fallback(),
      ),
    );
  }
}
