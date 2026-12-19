import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recart_mart/core/currency.dart';
import 'package:recart_mart/data/products_data.dart';
import 'package:recart_mart/services/cart_service.dart';
import 'package:recart_mart/services/favorites_service.dart';
import 'package:recart_mart/services/listings_service.dart';
import 'package:recart_mart/services/orders_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    CartService.items.value = <String, int>{};
    FavoritesService.favoriteIds.value = <String>{};
    ListingsService.userProducts.value = [];
    OrdersService.orders.value = [];
  });

  test('catalogue has at least 10 products per category x condition', () {
    const conditions = ['New', 'Used', 'Refurbished', 'Recycled'];
    const categories = [
      'Electronics',
      'Fashion',
      'Home & Furniture',
      'Appliances',
      'Mobiles',
      'Accessories',
      'Sports',
      'Beauty & Care',
    ];

    for (final category in categories) {
      for (final condition in conditions) {
        final count =
            sampleProducts
                .where(
                  (p) => p.category == category && p.condition == condition,
                )
                .length;
        expect(
          count,
          greaterThanOrEqualTo(10),
          reason: '$condition $category has only $count products',
        );
      }
    }

    // Ids must be unique so cart/wishlist references stay correct.
    final ids = sampleProducts.map((p) => p.id).toSet();
    expect(ids.length, sampleProducts.length);
  });

  test('formatPrice groups thousands in EGP', () {
    expect(formatPrice(349), 'EGP 349');
    expect(formatPrice(10999), 'EGP 10,999');
    expect(formatPrice(1234567), 'EGP 1,234,567');
  });

  test('cart adds, updates quantities and totals with delivery fee', () async {
    // AirPods Pro 2, EGP 10,999: free delivery above EGP 5,000.
    await CartService.add('19');
    expect(CartService.totalItems, 1);
    expect(CartService.subtotal, 10999);
    expect(CartService.deliveryFee, 0);
    expect(CartService.total, 10999);

    await CartService.setQuantity('19', 2);
    expect(CartService.subtotal, 21998);

    // Recycled Tote Bag, EGP 349: below the free-delivery threshold.
    await CartService.clear();
    await CartService.add('11');
    expect(CartService.subtotal, 349);
    expect(CartService.deliveryFee, 60);
    expect(CartService.total, 409);

    await CartService.remove('11');
    expect(CartService.cartItems, isEmpty);
  });

  test('cart persists across a reload', () async {
    await CartService.add('6', quantity: 2);
    CartService.items.value = <String, int>{};
    await CartService.load();
    expect(CartService.quantityOf('6'), 2);
  });

  test('favorites toggle and persist', () async {
    await FavoritesService.toggle('1');
    expect(FavoritesService.isFavorite('1'), isTrue);

    FavoritesService.favoriteIds.value = <String>{};
    await FavoritesService.load();
    expect(FavoritesService.isFavorite('1'), isTrue);

    await FavoritesService.toggle('1');
    expect(FavoritesService.isFavorite('1'), isFalse);
  });

  test('placing an order records it for the account screen', () async {
    await CartService.add('19');
    final order = await OrdersService.placeOrder(
      paymentMethod: 'Cash on Delivery',
      customerName: 'Nour Islam',
      phone: '01012345678',
      address: '12 Nile Street',
      city: 'Cairo',
    );

    expect(order.total, 10999);
    expect(order.items.single.name, 'AirPods Pro 2');
    expect(OrdersService.orders.value.single.id, order.id);

    OrdersService.orders.value = [];
    await OrdersService.load();
    expect(OrdersService.orders.value.single.total, 10999);
  });

  test('user listings join the catalogue and persist', () async {
    await ListingsService.addListing(
      name: 'My Old Phone',
      condition: 'Used',
      category: 'Mobiles',
      price: 5000,
      oldPrice: 6500,
      description: 'A well kept phone with charger and box.',
      sellerName: 'Nour',
    );

    final listing = ListingsService.userProducts.value.single;
    expect(ListingsService.findById(listing.id)?.name, 'My Old Phone');
    expect(ListingsService.allProducts.length, sampleProducts.length + 1);

    ListingsService.userProducts.value = [];
    await ListingsService.load();
    expect(ListingsService.userProducts.value.single.name, 'My Old Phone');

    await ListingsService.removeListing(listing.id);
    expect(ListingsService.userProducts.value, isEmpty);
  });
}
