import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../data/products_data.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/review.dart';
import 'firebase_service.dart';
import 'listings_service.dart';

/// Firestore data layer — the primary external backend for ReCart Mart.
///
/// Collections (see firestore.rules + docs/FIREBASE_SETUP.md):
///   products/{productId}            condition × category catalogue + listings
///   users/{uid}                     profile
///   users/{uid}/wishlist/{productId}
///   users/{uid}/cart/current       { items: {productId: quantity} }
///   orders/{orderId}                userId, items, totals, payment fields
///   users/{uid}/following/{seller}  followed sellers
///   reviews/{productId}_{userId}    product reviews (public read)
///
/// Every method is a safe no-op / empty result when Firebase is not
/// configured yet, so local demo mode keeps working unchanged.
class FirestoreService {
  static bool get isAvailable => FirebaseService.isAvailable;

  static FirebaseFirestore get _db => FirebaseFirestore.instance;
  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  // ---- Product mapping ---------------------------------------------------

  static Map<String, dynamic> productToMap(
    Product product, {
    bool seeded = false,
  }) {
    return {
      'name': product.name,
      'nameLower': product.name.toLowerCase(),
      'condition': product.condition,
      'category': product.category,
      'price': product.price,
      'oldPrice': product.oldPrice,
      'rating': product.rating,
      'reviews': product.reviews,
      'description': product.description,
      'conditionNote': product.conditionNote,
      'sellerName': product.sellerName,
      'sellerId': product.sellerId,
      'sellerRating': product.sellerRating,
      'sellerSales': product.sellerSales,
      'imageUrl': product.displayImageUrl,
      'seeded': seeded,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  static Product productFromMap(String id, Map<String, dynamic> json) {
    final condition = json['condition'] as String? ?? 'Used';
    final category = json['category'] as String? ?? 'Electronics';
    final price = (json['price'] as num?)?.toInt() ?? 0;
    final oldPrice = (json['oldPrice'] as num?)?.toInt() ?? price;
    return Product(
      id: id,
      name: json['name'] as String? ?? 'Product',
      condition: condition,
      category: category,
      price: price,
      oldPrice: oldPrice > price ? oldPrice : price,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviews: (json['reviews'] as num?)?.toInt() ?? 0,
      icon: ListingsService.iconForCategory(category),
      color: ListingsService.colorForCondition(condition),
      description: json['description'] as String? ?? '',
      conditionNote:
          json['conditionNote'] as String? ??
          ListingsService.conditionNoteFor(condition),
      sellerName: json['sellerName'] as String? ?? 'Recart Mart Seller',
      sellerRating: (json['sellerRating'] as num?)?.toDouble() ?? 0,
      sellerSales: (json['sellerSales'] as num?)?.toInt() ?? 0,
      imageUrl: json['imageUrl'] as String?,
      sellerId: json['sellerId'] as String?,
    );
  }

  // ---- Catalogue -----------------------------------------------------------

  /// Products filtered by condition first, then category — the core idea.
  /// Pass null/'All' to skip a dimension.
  static Future<List<Product>> fetchProducts({
    String? condition,
    String? category,
    int limit = 500,
  }) async {
    if (!isAvailable) return const [];
    try {
      Query<Map<String, dynamic>> query = _db.collection('products');
      if (condition != null && condition != 'All') {
        query = query.where('condition', isEqualTo: condition);
      }
      if (category != null && category != 'All') {
        query = query.where('category', isEqualTo: category);
      }
      final snapshot = await query.limit(limit).get();
      return snapshot.docs
          .map((doc) => productFromMap(doc.id, doc.data()))
          .toList();
    } catch (error) {
      debugPrint('Firestore fetchProducts failed, using local data: $error');
      return const [];
    }
  }

  static Future<int> catalogueCount() async {
    if (!isAvailable) return 0;
    try {
      final snapshot = await _db.collection('products').count().get();
      return snapshot.count ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// One-tap seed: writes the full built-in catalogue (347 products,
  /// at least 10 per condition × category) into Firestore.
  /// Safe to re-run: document ids are the stable product ids, so it
  /// overwrites the same docs instead of duplicating them.
  /// Returns how many products were written (0 in demo mode).
  static Future<int> seedCatalogue() async {
    if (!isAvailable) return 0;
    var written = 0;
    // Firestore batches allow 500 writes; 347 fits in one batch, but
    // chunk anyway so a bigger catalogue still works.
    for (var start = 0; start < sampleProducts.length; start += 400) {
      final batch = _db.batch();
      final chunk = sampleProducts.skip(start).take(400);
      for (final product in chunk) {
        batch.set(
          _db.collection('products').doc(product.id),
          productToMap(product, seeded: true),
          SetOptions(merge: true),
        );
        written++;
      }
      await batch.commit();
    }
    return written;
  }

  /// Seed only when the products collection is (nearly) empty.
  static Future<int> seedCatalogueIfNeeded() async {
    if (!isAvailable) return 0;
    if (await catalogueCount() >= sampleProducts.length) return 0;
    return seedCatalogue();
  }

  // ---- Listings --------------------------------------------------------------

  static Future<void> upsertListing(Product product) async {
    if (!isAvailable) return;
    try {
      await _db
          .collection('products')
          .doc(product.id)
          .set(productToMap(product), SetOptions(merge: true));
    } catch (error) {
      debugPrint('Firestore upsertListing failed: $error');
    }
  }

  static Future<void> deleteListing(String productId) async {
    if (!isAvailable) return;
    try {
      await _db.collection('products').doc(productId).delete();
    } catch (error) {
      debugPrint('Firestore deleteListing failed: $error');
    }
  }

  /// Upload a listing photo to Firebase Storage, returns its download URL.
  static Future<String?> uploadListingImage({
    required String productId,
    required Uint8List bytes,
    String contentType = 'image/jpeg',
  }) async {
    if (!isAvailable || _uid == null) return null;
    final ref = FirebaseStorage.instance.ref(
      'listings/${_uid!}/$productId.jpg',
    );
    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return ref.getDownloadURL();
  }

  // ---- User profile / wishlist / cart / following ---------------------------

  static Future<void> saveUserProfile({
    required String uid,
    required String name,
    required String email,
    String role = 'customer',
    String? storeName,
  }) async {
    if (!isAvailable) return;
    try {
      await _db.collection('users').doc(uid).set({
        'name': name,
        'email': email,
        'role': role,
        'storeName': storeName,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (error) {
      debugPrint('Firestore saveUserProfile failed: $error');
    }
  }

  /// Profile incl. role ('customer' | 'seller') and storeName.
  /// Null in demo mode / missing doc / offline: callers then fall
  /// back to the local session, and a missing role means customer.
  static Future<Map<String, dynamic>?> fetchUserProfile(String uid) async {
    if (!isAvailable) return null;
    try {
      final doc = await _db.collection('users').doc(uid).get();
      return doc.data();
    } catch (_) {
      return null;
    }
  }

  static Future<Set<String>> fetchWishlist() async {
    if (!isAvailable || _uid == null) return const {};
    try {
      final snapshot =
          await _db.collection('users').doc(_uid).collection('wishlist').get();
      return snapshot.docs.map((doc) => doc.id).toSet();
    } catch (_) {
      return const {};
    }
  }

  static Future<void> setWishlistItem(String productId, bool saved) async {
    if (!isAvailable || _uid == null) return;
    try {
      final ref = _db
          .collection('users')
          .doc(_uid)
          .collection('wishlist')
          .doc(productId);
      if (saved) {
        await ref.set({'savedAt': FieldValue.serverTimestamp()});
      } else {
        await ref.delete();
      }
    } catch (error) {
      debugPrint('Firestore wishlist sync failed: $error');
    }
  }

  static Future<void> saveCart(Map<String, int> items) async {
    if (!isAvailable || _uid == null) return;
    try {
      await _db
          .collection('users')
          .doc(_uid)
          .collection('cart')
          .doc('current')
          .set({'items': items, 'updatedAt': FieldValue.serverTimestamp()});
    } catch (error) {
      debugPrint('Firestore cart sync failed: $error');
    }
  }

  static Future<Set<String>> fetchFollowing() async {
    if (!isAvailable || _uid == null) return const {};
    try {
      final snapshot =
          await _db.collection('users').doc(_uid).collection('following').get();
      return snapshot.docs.map((doc) => doc.id).toSet();
    } catch (_) {
      return const {};
    }
  }

  static Future<void> setFollowing(String sellerName, bool following) async {
    if (!isAvailable || _uid == null) return;
    try {
      final ref = _db
          .collection('users')
          .doc(_uid)
          .collection('following')
          .doc(sellerName);
      if (following) {
        await ref.set({'followedAt': FieldValue.serverTimestamp()});
      } else {
        await ref.delete();
      }
    } catch (error) {
      debugPrint('Firestore following sync failed: $error');
    }
  }

  // ---- Orders ------------------------------------------------------------------

  static Future<void> saveOrder(Order order) async {
    if (!isAvailable) return;
    try {
      await _db.collection('orders').doc(order.id).set({
        ...order.toJson(),
        'userId': _uid,
        'userEmail': FirebaseAuth.instance.currentUser?.email,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (error) {
      debugPrint('Firestore saveOrder failed: $error');
    }
  }

  static Future<List<Order>> fetchMyOrders() async {
    if (!isAvailable || _uid == null) return const [];
    try {
      final snapshot =
          await _db.collection('orders').where('userId', isEqualTo: _uid).get();
      final orders =
          snapshot.docs.map((doc) => Order.fromJson(doc.data())).toList()
            ..sort((a, b) => b.date.compareTo(a.date));
      return orders;
    } catch (_) {
      return const [];
    }
  }

  // ---- Reviews ---------------------------------------------------------------

  /// Public read: everyone sees a product's reviews.
  static Future<List<ProductReview>> fetchReviews(String productId) async {
    if (!isAvailable) return const [];
    try {
      final snapshot =
          await _db
              .collection('reviews')
              .where('productId', isEqualTo: productId)
              .get();
      return snapshot.docs.map((doc) {
        final data = {...doc.data(), 'id': doc.id};
        final createdAt = data['createdAt'];
        if (createdAt is Timestamp) {
          data['createdAt'] = createdAt.toDate().toIso8601String();
        }
        return ProductReview.fromJson(data);
      }).toList();
    } catch (error) {
      debugPrint('Firestore fetchReviews failed: $error');
      return const [];
    }
  }

  /// Create/edit my review. Doc id is productId_userId, so one review
  /// per user per product is enforced by construction. Returns false
  /// when Firebase is unavailable or the write is rejected (e.g. the
  /// updated firestore.rules are not published yet) — the local copy
  /// in ReviewsService still keeps the review on this device.
  static Future<bool> saveReview(ProductReview review) async {
    if (!isAvailable || _uid == null) return false;
    try {
      await _db.collection('reviews').doc(review.id).set({
        'productId': review.productId,
        'userId': _uid,
        'userName': review.userName,
        'rating': review.rating,
        'comment': review.comment,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return true;
    } catch (error) {
      debugPrint('Firestore saveReview failed: $error');
      return false;
    }
  }
}
