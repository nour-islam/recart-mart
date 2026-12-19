import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recart_mart/data/products_data.dart';
import 'package:recart_mart/features/screens/account_screen.dart';
import 'package:recart_mart/features/screens/cart_screen.dart';
import 'package:recart_mart/features/screens/categories_screen.dart';
import 'package:recart_mart/features/screens/checkout_screen.dart';
import 'package:recart_mart/features/screens/home_screen.dart';
import 'package:recart_mart/features/screens/auth_screens.dart';
import 'package:recart_mart/features/screens/go_green_screen.dart';
import 'package:recart_mart/features/screens/notifications_screen.dart';
import 'package:recart_mart/features/screens/product_details_screen.dart';
import 'package:recart_mart/features/screens/products_screen.dart';
import 'package:recart_mart/features/screens/search_screen.dart';
import 'package:recart_mart/features/screens/sell_screen.dart';
import 'package:recart_mart/features/screens/seller_profile_screen.dart';
import 'package:recart_mart/features/screens/wishlist_screen.dart';
import 'package:recart_mart/services/cart_service.dart';
import 'package:recart_mart/services/favorites_service.dart';
import 'package:recart_mart/services/listings_service.dart';
import 'package:recart_mart/services/orders_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    CartService.items.value = <String, int>{};
    FavoritesService.favoriteIds.value = <String>{};
    ListingsService.userProducts.value = [];
    ListingsService.remoteProducts.value = [];
    OrdersService.orders.value = [];
  });

  Future<void> pumpPhone(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pump();
    expect(tester.takeException(), isNull);
  }

  testWidgets('every screen renders at phone size without overflow', (
    tester,
  ) async {
    final screens = <String, Widget>{
      'Welcome Choice': const WelcomeChoiceScreen(),
      'Customer Login': const CustomerLoginScreen(),
      'Seller Login': const SellerLoginScreen(),
      'Customer Register': const CustomerRegisterScreen(),
      'Seller Register': const SellerRegisterScreen(),
      'Go Green': const GoGreenScreen(),
      'Home': const HomeScreen(),
      'Categories': const CategoriesScreen(initialCondition: 'Used'),
      'Products Used Electronics': const ProductsScreen(
        condition: 'Used',
        category: 'Electronics',
      ),
      'Products Recycled All': const ProductsScreen(
        condition: 'Recycled',
        category: 'All',
      ),
      'Search': const SearchScreen(),
      'Product Details': ProductDetailsScreen(product: sampleProducts.first),
      'Seller': SellerProfileScreen(
        sellerName: sampleProducts.first.sellerName,
      ),
      'Cart empty': const CartScreen(),
      'Checkout empty': const CheckoutScreen(),
      'Wishlist empty': const WishlistScreen(),
      'Account': const AccountScreen(),
      'Sell': const SellScreen(),
      'Notifications': const NotificationsScreen(),
    };
    for (final entry in screens.entries) {
      await pumpPhone(tester, entry.value);
    }
  });

  // Individual pumps so a failure names the broken screen.
  for (final entry
      in <String, Widget Function()>{
        'Welcome Choice': () => const WelcomeChoiceScreen(),
        'Customer Login': () => const CustomerLoginScreen(),
        'Seller Login': () => const SellerLoginScreen(),
        'Customer Register': () => const CustomerRegisterScreen(),
        'Seller Register': () => const SellerRegisterScreen(),
        'Go Green': () => const GoGreenScreen(),
        'Categories': () => const CategoriesScreen(initialCondition: 'Used'),
        'Search': () => const SearchScreen(),
        'Seller':
            () => SellerProfileScreen(
              sellerName: sampleProducts.first.sellerName,
            ),
        'Account': () => const AccountScreen(),
        'Sell': () => const SellScreen(),
        'Notifications': () => const NotificationsScreen(),
        'Wishlist': () => const WishlistScreen(),
      }.entries) {
    testWidgets('${entry.key} renders alone', (tester) async {
      await pumpPhone(tester, entry.value());
    });
  }

  testWidgets('checkout with items shows card test-mode option', (
    tester,
  ) async {
    await CartService.add(sampleProducts.first.id);
    await pumpPhone(tester, const CheckoutScreen());
    // The fixed header + bottom bar make the page scroll a little more,
    // so scroll the payment options into view before asserting.
    await tester.scrollUntilVisible(
      find.text('Card (Paymob)'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(find.text('Card (Paymob)'), findsOneWidget);
    expect(find.textContaining('Test Mode'), findsWidgets);
  });

  testWidgets('products page honours condition x category', (tester) async {
    await pumpPhone(
      tester,
      const ProductsScreen(condition: 'Used', category: 'Electronics'),
    );
    expect(find.text('Used Electronics products'), findsOneWidget);
  });
}
