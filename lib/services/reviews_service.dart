import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';
import '../models/review.dart';
import 'auth_service.dart';
import 'firestore_service.dart';

/// Product reviews: Firestore `reviews` collection online, with a
/// local SharedPreferences copy so writing a review always works —
/// in demo mode, offline, or before the updated firestore.rules are
/// published in the Firebase Console.
///
/// One review per user per product: submitting again edits your
/// existing review instead of adding a duplicate.
class ReviewsService {
  static const String _prefsKey = 'product_reviews_v1';

  /// Real (non-sample) reviews loaded this session, by product id.
  static final Map<String, List<ProductReview>> _cache = {};

  static String get _myUserId =>
      AuthService.currentUserId ?? AuthService.currentUser ?? 'local-user';

  static List<ProductReview> cachedReal(String productId) =>
      List.unmodifiable(_cache[productId] ?? const []);

  /// Load real reviews for a product: local copy first, then merged
  /// with Firestore (Firestore wins per user, so an edited review
  /// shows its newest version everywhere).
  static Future<List<ProductReview>> load(String productId) async {
    final byUser = <String, ProductReview>{};
    for (final review in await _loadLocal(productId)) {
      byUser[review.userId] = review;
    }
    for (final review in await FirestoreService.fetchReviews(productId)) {
      byUser[review.userId] = review;
    }
    final reviews =
        byUser.values.toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _cache[productId] = reviews;
    return reviews;
  }

  /// Everything shown on Product Details: real reviews first (newest
  /// first), then the deterministic sample reviews.
  static List<ProductReview> displayReviews(
    Product product,
    List<ProductReview> real,
  ) {
    return [...real, ...sampleReviews(product)];
  }

  /// Save (or edit) my review. Returns true when it also reached
  /// Firestore; false means it is saved on this device only for now
  /// (demo mode / offline / rules not published yet).
  static Future<bool> submit({
    required Product product,
    required int rating,
    required String comment,
  }) async {
    final review = ProductReview(
      id: '${product.id}_$_myUserId',
      productId: product.id,
      userId: _myUserId,
      userName: AuthService.displayName,
      rating: rating.clamp(1, 5),
      comment: comment.trim(),
      createdAt: DateTime.now(),
    );

    // Local first: the review appears immediately and survives
    // reopening the app even with no backend.
    final all = await _loadAllLocal();
    all.removeWhere((r) => r.productId == product.id && r.userId == _myUserId);
    all.add(review);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefsKey,
      jsonEncode(all.map((r) => r.toJson()).toList()),
    );

    final cached =
        [...cachedReal(product.id)]
          ..removeWhere((r) => r.userId == _myUserId)
          ..insert(0, review);
    _cache[product.id] = cached;

    return FirestoreService.saveReview(review);
  }

  static ProductReview? myReview(String productId) {
    for (final review in cachedReal(productId)) {
      if (review.userId == _myUserId) return review;
    }
    return null;
  }

  static Future<List<ProductReview>> _loadAllLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => ProductReview.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<ProductReview>> _loadLocal(String productId) async {
    final all = await _loadAllLocal();
    return all.where((r) => r.productId == productId).toList();
  }

  // ---- Aggregates ----------------------------------------------------

  static double averageOf(List<ProductReview> reviews) {
    if (reviews.isEmpty) return 0;
    final total = reviews.fold<int>(0, (sum, r) => sum + r.rating);
    return total / reviews.length;
  }

  /// Count of reviews per star value, index 0 = 5 stars ... 4 = 1 star.
  static List<int> distributionOf(List<ProductReview> reviews) {
    final counts = List<int>.filled(5, 0);
    for (final review in reviews) {
      counts[5 - review.rating.clamp(1, 5)]++;
    }
    return counts;
  }

  // ---- Deterministic sample reviews ----------------------------------
  //
  // Catalogue products ship with a rating but no written reviews, so
  // every product gets 3 stable sample reviews (same product -> same
  // reviews every launch) under the real ones. Ratings hover around
  // the product's catalogue rating so the average stays believable.

  static const List<String> _names = [
    'Ahmed M.',
    'سارة خالد',
    'Mona Adel',
    'Karim Samy',
    'نور الهدى',
    'Omar Farouk',
    'Huda Nasser',
    'يوسف علي',
    'Mariam T.',
    'Mostafa R.',
  ];

  static List<String> _commentsFor(Product product) {
    final conditionNote = switch (product.condition) {
      'Used' => 'الحالة زي الوصف بالظبط، ومفيش مفاجآت.',
      'Refurbished' =>
        'Looks and works like new, you would not guess it was refurbished.',
      'Recycled' => 'فكرة حلوة إن الخامة معاد تدويرها والجودة كويسة.',
      _ => 'Brand new and sealed, exactly as described.',
    };
    return [
      'Great quality for the price, delivery was fast too. '
          'Highly recommended!',
      conditionNote,
      'اشتريته من هنا وكان أرخص من بره، والبائع رد عليّا بسرعة. '
          'تجربة محترمة.',
      'Good product overall, packaging was neat and it arrived on time.',
      'جودة ممتازة مقابل السعر، وهطلب من نفس البائع تاني إن شاء الله.',
      'Matches the photos and description. Very happy with it so far.',
    ];
  }

  static List<ProductReview> sampleReviews(Product product) {
    var hash = 0;
    for (final unit in product.id.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    final comments = _commentsFor(product);
    final base = product.rating <= 0 ? 4.5 : product.rating;
    final offsets = [0.4, -0.3, 0.1];
    return List.generate(3, (i) {
      final rating = (base + offsets[i]).round().clamp(3, 5);
      return ProductReview(
        id: 'sample-${product.id}-$i',
        productId: product.id,
        userId: 'sample-user-${(hash + i * 7) % _names.length}',
        userName: _names[(hash + i * 3) % _names.length],
        rating: rating,
        comment: comments[(hash + i * 2) % comments.length],
        createdAt: DateTime.now().subtract(
          Duration(days: 3 + ((hash >> (i * 4)) % 40) + i * 9),
        ),
        isSample: true,
      );
    });
  }

  /// Test hook: forget in-memory cache (local storage untouched).
  static void clearCacheForTest() => _cache.clear();
}
