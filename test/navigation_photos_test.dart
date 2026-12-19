import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recart_mart/data/products_data.dart';
import 'package:recart_mart/features/screens/account_screen.dart';
import 'package:recart_mart/features/screens/app_shell.dart';
import 'package:recart_mart/features/screens/cart_screen.dart';
import 'package:recart_mart/features/screens/categories_screen.dart';
import 'package:recart_mart/features/screens/home_screen.dart';
import 'package:recart_mart/features/screens/product_details_screen.dart';
import 'package:recart_mart/features/screens/products_screen.dart';
import 'package:recart_mart/features/screens/search_screen.dart';
import 'package:recart_mart/features/screens/sell_screen.dart';
import 'package:recart_mart/features/screens/wishlist_screen.dart';
import 'package:recart_mart/services/cart_service.dart';
import 'package:recart_mart/services/favorites_service.dart';
import 'package:recart_mart/services/firestore_service.dart';
import 'package:recart_mart/services/listings_service.dart';
import 'package:recart_mart/services/orders_service.dart';
import 'package:recart_mart/widgets/product_image.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const orange = Color(0xFFF57C00);
  const slate = Color(0xFF64748B);

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    CartService.items.value = <String, int>{};
    FavoritesService.favoriteIds.value = <String>{};
    ListingsService.userProducts.value = [];
    ListingsService.remoteProducts.value = [];
    OrdersService.orders.value = [];
    AppShell.lastTabIndex = 0;
  });

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pump();
    expect(tester.takeException(), isNull);
  }

  Icon tabIcon(WidgetTester tester, int index) {
    return tester.widget<Icon>(
      find.descendant(
        of: find.byKey(ValueKey('app-shell-tab-$index')),
        matching: find.byType(Icon),
      ),
    );
  }

  void expectOnlySelected(WidgetTester tester, int index) {
    for (var i = 0; i < 5; i++) {
      if (i == index) {
        expect(
          find.byKey(ValueKey('app-shell-tab-selected-$i')),
          findsOneWidget,
          reason: 'tab $i should be the selected one',
        );
        expect(tabIcon(tester, i).color, orange);
      } else {
        expect(
          find.byKey(ValueKey('app-shell-tab-selected-$i')),
          findsNothing,
          reason: 'tab $i must not look selected',
        );
        expect(tabIcon(tester, i).color, slate);
      }
    }
  }

  testWidgets('Home is orange only on Home; Categories takes over', (
    tester,
  ) async {
    await pumpScreen(tester, const HomeScreen());
    expectOnlySelected(tester, 0);
    expect(tabIcon(tester, 0).icon, Icons.home);
    expect(tabIcon(tester, 1).icon, Icons.grid_view_outlined);

    await tester.tap(find.byKey(const ValueKey('app-shell-tab-1')));
    await tester.pumpAndSettle();
    expectOnlySelected(tester, 1);
    // Home must not stay filled/blue while in Categories.
    expect(tabIcon(tester, 0).icon, Icons.home_outlined);
    expect(tabIcon(tester, 0).color, isNot(const Color(0xFF0B1F44)));
    expect(tabIcon(tester, 1).icon, Icons.grid_view);
  });

  testWidgets('nested pages inherit their origin tab', (tester) async {
    await pumpScreen(tester, const CategoriesScreen());
    expectOnlySelected(tester, 1);

    // Products opened from Categories keeps Categories selected.
    await pumpScreen(
      tester,
      const ProductsScreen(condition: 'Used', category: 'Electronics'),
    );
    expectOnlySelected(tester, 1);

    // Product Details / Search / Cart from there keep it too.
    await pumpScreen(
      tester,
      ProductDetailsScreen(product: sampleProducts.first),
    );
    expectOnlySelected(tester, 1);
    await pumpScreen(tester, const SearchScreen());
    expectOnlySelected(tester, 1);
    await pumpScreen(tester, const CartScreen());
    expectOnlySelected(tester, 1);
  });

  testWidgets('Sell, Wishlist and Account select themselves', (tester) async {
    await pumpScreen(tester, const SellScreen());
    expectOnlySelected(tester, 2);
    await pumpScreen(tester, const WishlistScreen());
    expectOnlySelected(tester, 3);
    expect(tabIcon(tester, 3).icon, Icons.favorite);
    await pumpScreen(tester, const AccountScreen());
    expectOnlySelected(tester, 4);
    expect(tabIcon(tester, 4).icon, Icons.person);
  });

  testWidgets('product cards show real photos, not icon tiles', (tester) async {
    await pumpScreen(tester, const HomeScreen());
    expect(find.byType(ProductImage), findsWidgets);
    final image = tester.widget<Image>(
      find
          .descendant(
            of: find.byType(ProductImage).first,
            matching: find.byType(Image),
          )
          .first,
    );
    expect(image.image, isA<NetworkImage>());
  });

  test('every catalogue product has a real photo URL', () {
    expect(sampleProducts.length, 347);
    for (final product in sampleProducts) {
      expect(product.displayImageUrl, startsWith('https://'));
    }
    final distinct = sampleProducts.map((p) => p.displayImageUrl).toSet();
    expect(distinct.length, greaterThan(30));
  });

  test('at least 10 products per condition x category', () {
    const conditions = ['New', 'Used', 'Refurbished', 'Recycled'];
    const categories = [
      'Electronics',
      'Mobiles',
      'Fashion',
      'Home & Furniture',
      'Appliances',
      'Accessories',
      'Sports',
      'Beauty & Care',
    ];
    for (final condition in conditions) {
      for (final category in categories) {
        final count =
            sampleProducts
                .where(
                  (p) => p.condition == condition && p.category == category,
                )
                .length;
        expect(count, greaterThanOrEqualTo(10), reason: '$condition $category');
      }
    }
  });

  test(
    'Firestore docs without imageUrl still get a photo; seed writes one',
    () {
      final fromFirestore = FirestoreService.productFromMap('abc', {
        'name': 'Used iPhone 12',
        'condition': 'Used',
        'category': 'Mobiles',
        'price': 16999,
        'oldPrice': 21499,
        // no imageUrl: seeded before photos existed
      });
      expect(fromFirestore.displayImageUrl, startsWith('https://'));

      final map = FirestoreService.productToMap(sampleProducts.first);
      expect(map['imageUrl'], sampleProducts.first.displayImageUrl);
      expect(map['condition'], sampleProducts.first.condition);
      expect(map['category'], sampleProducts.first.category);
    },
  );

  test('Firestore catalogue wins over local when loaded', () {
    final remote = FirestoreService.productFromMap('remote-1', {
      'name': 'Firestore Only Product',
      'condition': 'New',
      'category': 'Electronics',
      'price': 100,
      'oldPrice': 200,
      'imageUrl': 'https://example.com/p.jpg',
    });
    ListingsService.remoteProducts.value = [remote];
    expect(ListingsService.allProducts.map((p) => p.id), contains('remote-1'));
    expect(
      ListingsService.allProducts.map((p) => p.id),
      isNot(contains(sampleProducts.first.id)),
    );
  });
}
