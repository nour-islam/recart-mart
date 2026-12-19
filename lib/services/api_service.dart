import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/product.dart';

/// Client for the ReCart Mart REST API (see `backend/` in this repo).
///
/// The app still runs on its built-in local catalogue by default, so the
/// live demo never depends on a hosted server. This client is ready to
/// use as soon as the API is deployed: point it at the public URL with
///
/// ```bash
/// flutter run --dart-define=RECART_API_URL=https://your-api.onrender.com
/// ```
///
/// or pass [baseUrl] to the constructor. For a phone/emulator talking to
/// a locally running API, use your computer's LAN IP instead of
/// `localhost` (Android emulator: `http://10.0.2.2:3000`).
class ApiService {
  ApiService({String? baseUrl, http.Client? client})
    : baseUrl =
          baseUrl ??
          const String.fromEnvironment(
            'RECART_API_URL',
            defaultValue: 'http://localhost:3000',
          ),
      _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  /// JWT from [login]/[register]; sent as `Authorization: Bearer ...`.
  String? token;

  bool get isLoggedIn => token != null;

  // ---- Meta -------------------------------------------------------------

  Future<Map<String, dynamic>> health() => _get('/health');

  Future<List<dynamic>> categories() async =>
      (await _get('/categories'))['categories'] as List<dynamic>;

  Future<List<dynamic>> conditions() async =>
      (await _get('/conditions'))['conditions'] as List<dynamic>;

  // ---- Auth -------------------------------------------------------------

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final data = await _post('/auth/register', {
      'name': name,
      'email': email,
      'password': password,
    });
    token = data['token'] as String?;
    return data;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final data = await _post('/auth/login', {
      'email': email,
      'password': password,
    });
    token = data['token'] as String?;
    return data;
  }

  Future<Map<String, dynamic>> me() => _get('/auth/me');

  void logout() => token = null;

  // ---- Products -----------------------------------------------------------

  /// Products filtered by condition first, then category - the core
  /// ReCart Mart idea. Returns the API pagination envelope:
  /// `{ items: [...], pagination: { page, limit, total, totalPages } }`.
  Future<Map<String, dynamic>> products({
    String? condition,
    String? category,
    String? search,
    String? sellerId,
    num? minPrice,
    num? maxPrice,
    String? sort,
    int page = 1,
    int limit = 20,
  }) {
    return _get('/products', {
      if (condition != null) 'condition': condition,
      if (category != null) 'category': category,
      if (search != null) 'search': search,
      if (sellerId != null) 'sellerId': sellerId,
      if (minPrice != null) 'minPrice': '$minPrice',
      if (maxPrice != null) 'maxPrice': '$maxPrice',
      if (sort != null) 'sort': sort,
      'page': '$page',
      'limit': '$limit',
    });
  }

  /// Same as [products] but mapped to the app's [Product] model.
  Future<List<Product>> productList({
    String? condition,
    String? category,
    String? search,
    int page = 1,
    int limit = 20,
  }) async {
    final data = await products(
      condition: condition,
      category: category,
      search: search,
      page: page,
      limit: limit,
    );
    return (data['items'] as List<dynamic>)
        .map((item) => productFromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> product(String id) => _get('/products/$id');

  Future<Map<String, dynamic>> createProduct({
    required String name,
    required String condition,
    required String category,
    required int price,
    int? oldPrice,
    String? description,
    String? conditionNote,
  }) {
    return _post('/products', {
      'name': name,
      'condition': condition,
      'category': category,
      'price': price,
      if (oldPrice != null) 'oldPrice': oldPrice,
      if (description != null) 'description': description,
      if (conditionNote != null) 'conditionNote': conditionNote,
    });
  }

  Future<Map<String, dynamic>> updateProduct(
    String id,
    Map<String, dynamic> fields,
  ) => _put('/products/$id', fields);

  Future<Map<String, dynamic>> deleteProduct(String id) =>
      _delete('/products/$id');

  // ---- Sellers ------------------------------------------------------------

  Future<List<dynamic>> sellers() async =>
      (await _get('/sellers'))['sellers'] as List<dynamic>;

  Future<Map<String, dynamic>> seller(String id) => _get('/sellers/$id');

  Future<Map<String, dynamic>> sellerProducts(
    String id, {
    int page = 1,
    int limit = 20,
  }) => _get('/sellers/$id/products', {'page': '$page', 'limit': '$limit'});

  // ---- Wishlist -------------------------------------------------------------

  Future<Map<String, dynamic>> wishlist() => _get('/wishlist');

  Future<Map<String, dynamic>> addToWishlist(String productId) =>
      _post('/wishlist', {'productId': productId});

  Future<Map<String, dynamic>> removeFromWishlist(String productId) =>
      _delete('/wishlist/$productId');

  // ---- Cart ---------------------------------------------------------------

  Future<Map<String, dynamic>> cart() async =>
      (await _get('/cart'))['cart'] as Map<String, dynamic>;

  Future<Map<String, dynamic>> addToCart(
    String productId, {
    int quantity = 1,
  }) => _post('/cart', {'productId': productId, 'quantity': quantity});

  Future<Map<String, dynamic>> setCartQuantity(
    String productId,
    int quantity,
  ) => _put('/cart/$productId', {'quantity': quantity});

  Future<Map<String, dynamic>> removeFromCart(String productId) =>
      _delete('/cart/$productId');

  Future<Map<String, dynamic>> clearCart() => _delete('/cart');

  // ---- Orders ---------------------------------------------------------------

  /// Checkout: turns the server cart into an order and clears it.
  Future<Map<String, dynamic>> checkout({
    required String name,
    required String phone,
    required String address,
    required String city,
    String? email,
    String paymentMethod = 'Cash on Delivery',
  }) {
    return _post('/orders', {
      'name': name,
      'phone': phone,
      'address': address,
      'city': city,
      if (email != null) 'email': email,
      'paymentMethod': paymentMethod,
    });
  }

  Future<List<dynamic>> orders() async =>
      (await _get('/orders'))['orders'] as List<dynamic>;

  Future<Map<String, dynamic>> order(String id) => _get('/orders/$id');

  // ---- Mapping --------------------------------------------------------------

  static const Map<String, IconData> _categoryIcons = {
    'Electronics': Icons.laptop_mac,
    'Fashion': Icons.checkroom,
    'Home & Furniture': Icons.chair_outlined,
    'Appliances': Icons.local_laundry_service_outlined,
    'Mobiles': Icons.smartphone,
    'Accessories': Icons.headphones,
    'Sports': Icons.sports_basketball,
    'Beauty & Care': Icons.spa_outlined,
  };

  static const Map<String, Color> _conditionColors = {
    'New': Color(0xFF0B1F44),
    'Used': Color(0xFFF57C00),
    'Refurbished': Color(0xFF22C55E),
    'Recycled': Color(0xFF22C55E),
  };

  /// Map an API product JSON object to the app's [Product] model.
  static Product productFromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      condition: json['condition'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toInt(),
      oldPrice:
          (json['oldPrice'] as num?)?.toInt() ?? (json['price'] as num).toInt(),
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviews: (json['reviews'] as num?)?.toInt() ?? 0,
      icon: _categoryIcons[json['category']] ?? Icons.shopping_bag_outlined,
      color: _conditionColors[json['condition']] ?? const Color(0xFF0B1F44),
      description: json['description'] as String? ?? '',
      conditionNote: json['conditionNote'] as String? ?? '',
      sellerName: json['sellerName'] as String? ?? 'Recart Mart Seller',
      sellerRating: (json['sellerRating'] as num?)?.toDouble() ?? 0,
      sellerSales: (json['sellerSales'] as num?)?.toInt() ?? 0,
    );
  }

  // ---- HTTP plumbing --------------------------------------------------------

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$baseUrl$path').replace(queryParameters: query);

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, String>? query,
  ]) async => _decode(
    await _client
        .get(_uri(path, query), headers: _headers)
        .timeout(const Duration(seconds: 15)),
  );

  Future<Map<String, dynamic>> _post(String path, Object body) async => _decode(
    await _client
        .post(_uri(path), headers: _headers, body: jsonEncode(body))
        .timeout(const Duration(seconds: 15)),
  );

  Future<Map<String, dynamic>> _put(String path, Object body) async => _decode(
    await _client
        .put(_uri(path), headers: _headers, body: jsonEncode(body))
        .timeout(const Duration(seconds: 15)),
  );

  Future<Map<String, dynamic>> _delete(String path) async => _decode(
    await _client
        .delete(_uri(path), headers: _headers)
        .timeout(const Duration(seconds: 15)),
  );

  Map<String, dynamic> _decode(http.Response response) {
    Object? decoded;
    try {
      decoded =
          response.body.isEmpty
              ? <String, dynamic>{}
              : jsonDecode(response.body);
    } catch (_) {
      throw ApiException(response.statusCode, 'Unexpected API response');
    }
    if (decoded is! Map<String, dynamic>) {
      throw ApiException(response.statusCode, 'Unexpected API response');
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return (decoded['data'] as Map<String, dynamic>?) ?? decoded;
    }
    final error = decoded['error'] as Map<String, dynamic>?;
    throw ApiException(
      response.statusCode,
      error?['message'] as String? ?? 'Request failed',
      code: error?['code'] as String?,
    );
  }
}

class ApiException implements Exception {
  ApiException(this.statusCode, this.message, {this.code});

  final int statusCode;
  final String message;
  final String? code;

  @override
  String toString() => 'ApiException($statusCode): $message';
}
