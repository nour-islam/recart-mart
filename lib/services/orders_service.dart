import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/order.dart';
import 'cart_service.dart';
import 'firestore_service.dart';

/// Orders placed from Checkout, stored locally with shared_preferences
/// so the Account screen can show them until Firebase is connected.
class OrdersService {
  static const String _key = 'orders';

  static final ValueNotifier<List<Order>> orders = ValueNotifier<List<Order>>(
    <Order>[],
  );

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved == null || saved.isEmpty) return;

    try {
      final decoded = jsonDecode(saved) as List<dynamic>;
      orders.value =
          decoded
              .map((item) => Order.fromJson(item as Map<String, dynamic>))
              .toList();
    } catch (_) {
      orders.value = <Order>[];
    }
  }

  /// Creates an order from the current cart contents. The caller is
  /// responsible for clearing the cart after a successful order.
  static Future<Order> placeOrder({
    required String paymentMethod,
    required String customerName,
    required String phone,
    required String address,
    required String city,
    String paymentStatus = 'Unpaid',
    String? paymentReference,
    String? status,
    int discount = 0,
    String? couponCode,
  }) async {
    final cartItems = CartService.cartItems;

    final order = Order(
      id: 'RM-${DateTime.now().millisecondsSinceEpoch}',
      date: DateTime.now(),
      items:
          cartItems
              .map(
                (item) => OrderItem(
                  productId: item.product.id,
                  name: item.product.name,
                  price: item.product.price,
                  quantity: item.quantity,
                ),
              )
              .toList(),
      subtotal: CartService.subtotal,
      discount: discount,
      couponCode: couponCode,
      deliveryFee: CartService.deliveryFee,
      // Discounted total: subtotal - discount + delivery (never < 0).
      total: (CartService.subtotal - discount + CartService.deliveryFee).clamp(
        0,
        1 << 62,
      ),
      paymentMethod: paymentMethod,
      customerName: customerName,
      phone: phone,
      address: address,
      city: city,
      status: status ?? 'Processing',
      paymentStatus: paymentStatus,
      paymentReference: paymentReference,
    );

    orders.value = [order, ...orders.value];
    await _save();
    await FirestoreService.saveOrder(order);
    return order;
  }

  /// Merge orders stored in Firestore for the signed-in user.
  static Future<void> loadRemote() async {
    final remote = await FirestoreService.fetchMyOrders();
    if (remote.isEmpty) return;
    final byId = {for (final o in orders.value) o.id: o};
    for (final order in remote) {
      byId[order.id] = order;
    }
    orders.value =
        byId.values.toList()..sort((a, b) => b.date.compareTo(a.date));
    await _save();
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      orders.value.map((order) => order.toJson()).toList(),
    );
    await prefs.setString(_key, encoded);
  }
}
