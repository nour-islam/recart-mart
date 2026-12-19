import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recart_mart/data/products_data.dart';
import 'package:recart_mart/features/screens/account_screen.dart';
import 'package:recart_mart/features/screens/cart_screen.dart';
import 'package:recart_mart/features/screens/categories_screen.dart';
import 'package:recart_mart/features/screens/home_screen.dart';
import 'package:recart_mart/features/screens/product_details_screen.dart';
import 'package:recart_mart/features/screens/sell_screen.dart';
import 'package:recart_mart/services/cart_service.dart';

void main() {
  Future<void> pumpPhone(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pump();
    expect(tester.takeException(), isNull);
  }

  testWidgets('home renders at phone size without overflow', (tester) async {
    await pumpPhone(tester, const HomeScreen());
    expect(find.text('Trending Products'), findsOneWidget);
    expect(find.text('Add to Cart'), findsWidgets);
  });

  testWidgets('categories renders condition-first choices', (tester) async {
    await pumpPhone(tester, const CategoriesScreen(initialCondition: 'Used'));
    expect(find.text('Shop by Condition'), findsOneWidget);
    expect(find.text('Used Products by Category'), findsOneWidget);
  });

  testWidgets('product details renders with EGP price', (tester) async {
    await pumpPhone(
      tester,
      ProductDetailsScreen(product: sampleProducts.first),
    );
    expect(find.text('EGP 18,999'), findsOneWidget);
    expect(find.text('Buy Now'), findsOneWidget);
  });

  testWidgets('empty cart shows its empty state', (tester) async {
    CartService.items.value = <String, int>{};
    await pumpPhone(tester, const CartScreen());
    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('account and sell screens render', (tester) async {
    await pumpPhone(tester, const AccountScreen());
    expect(find.text('My Orders'), findsOneWidget);

    // Signed out / customer: Sell tab is the Become a Seller intro.
    // The seller dashboard itself is covered in auth_roles_test.dart.
    await pumpPhone(tester, const SellScreen());
    expect(find.text('Become a Seller'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('Open My Store'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Open My Store'), findsOneWidget);
  });
}
