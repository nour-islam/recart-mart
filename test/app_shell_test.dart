import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recart_mart/data/products_data.dart';
import 'package:recart_mart/features/screens/account_screen.dart';
import 'package:recart_mart/features/screens/cart_screen.dart';
import 'package:recart_mart/features/screens/checkout_screen.dart';
import 'package:recart_mart/features/screens/home_screen.dart';
import 'package:recart_mart/features/screens/login_screen.dart';
import 'package:recart_mart/features/screens/notifications_screen.dart';
import 'package:recart_mart/features/screens/product_details_screen.dart';
import 'package:recart_mart/features/screens/search_screen.dart';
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

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pump();
    expect(tester.takeException(), isNull);
  }

  void expectShell() {
    expect(find.byKey(const ValueKey('app-shell-header')), findsOneWidget);
    expect(find.byKey(const ValueKey('app-shell-bottom-nav')), findsOneWidget);
    expect(find.byKey(const ValueKey('app-shell-logo')), findsOneWidget);
    expect(find.byKey(const ValueKey('app-shell-cart')), findsOneWidget);
    for (final label in ['Home', 'Categories', 'Sell', 'Wishlist', 'Account']) {
      expect(find.text(label), findsWidgets, reason: 'tab $label');
    }
  }

  testWidgets('header and bottom nav stay on pushed app pages', (tester) async {
    final pages = <String, Widget>{
      'Product Details': ProductDetailsScreen(product: sampleProducts.first),
      'Checkout': const CheckoutScreen(),
      'Search': const SearchScreen(),
      'Notifications': const NotificationsScreen(),
      'Cart': const CartScreen(),
      'Account': const AccountScreen(),
    };
    for (final entry in pages.entries) {
      await pumpScreen(tester, entry.value);
      expectShell();
    }
  });

  testWidgets('shell looks right at desktop/web width', (tester) async {
    await pumpScreen(tester, const HomeScreen(), size: const Size(1280, 800));
    expectShell();
    await pumpScreen(
      tester,
      ProductDetailsScreen(product: sampleProducts.first),
      size: const Size(1280, 800),
    );
    expectShell();
  });

  testWidgets('tapping a tab from a pushed page returns to that tab', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      ProductDetailsScreen(product: sampleProducts.first),
    );
    expectShell();

    await tester.tap(find.byKey(const ValueKey('app-shell-tab-3')));
    await tester.pumpAndSettle();
    expect(find.text('My Wishlist'), findsWidgets);
    expectShell();

    await tester.tap(find.byKey(const ValueKey('app-shell-tab-0')));
    await tester.pumpAndSettle();
    expect(find.text('Trending Products'), findsOneWidget);
    expectShell();

    await tester.tap(find.byKey(const ValueKey('app-shell-tab-1')));
    await tester.pumpAndSettle();
    expect(find.text('Categories'), findsWidgets);
    expectShell();
  });

  testWidgets('cart badge updates live and cart icon opens cart', (
    tester,
  ) async {
    await pumpScreen(tester, const HomeScreen());
    expect(find.byKey(const ValueKey('cart-badge')), findsNothing);

    await CartService.add(sampleProducts.first.id, quantity: 2);
    await tester.pump();
    expect(find.byKey(const ValueKey('cart-badge')), findsOneWidget);
    expect(find.text('2'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('app-shell-cart')));
    await tester.pumpAndSettle();
    expect(find.text('My Cart'), findsWidgets);
    expectShell();
  });

  testWidgets('login stays clean without the shell', (tester) async {
    await pumpScreen(tester, const LoginScreen());
    expect(find.byKey(const ValueKey('app-shell-header')), findsNothing);
    expect(find.byKey(const ValueKey('app-shell-bottom-nav')), findsNothing);
  });
}
