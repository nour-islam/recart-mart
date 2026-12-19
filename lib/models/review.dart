/// A customer review of one product.
///
/// Real reviews are stored in Firestore `reviews/{productId}_{userId}`
/// (one review per user per product — submitting again edits it) with
/// a local SharedPreferences copy as offline/demo fallback. Sample
/// reviews are generated deterministically for catalogue products so
/// no product page opens with an empty reviews section; they are
/// never written to the database.
class ProductReview {
  final String id;
  final String productId;
  final String userId;
  final String userName;
  final int rating; // 1..5
  final String comment;
  final DateTime createdAt;
  final bool isSample;

  const ProductReview({
    required this.id,
    required this.productId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.isSample = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'productId': productId,
    'userId': userId,
    'userName': userName,
    'rating': rating,
    'comment': comment,
    'createdAt': createdAt.toIso8601String(),
    'isSample': isSample,
  };

  factory ProductReview.fromJson(Map<String, dynamic> json) {
    final rawDate = json['createdAt'];
    return ProductReview(
      id: json['id'] as String? ?? '',
      productId: json['productId'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      userName: json['userName'] as String? ?? 'Customer',
      rating: (json['rating'] as num?)?.toInt().clamp(1, 5) ?? 5,
      comment: json['comment'] as String? ?? '',
      createdAt:
          rawDate is String
              ? (DateTime.tryParse(rawDate) ?? DateTime.now())
              : DateTime.now(),
      isSample: json['isSample'] as bool? ?? false,
    );
  }
}
