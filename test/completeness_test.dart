import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recart_mart/data/products_data.dart';
import 'package:recart_mart/features/screens/addresses_screen.dart';
import 'package:recart_mart/features/screens/checkout_screen.dart';
import 'package:recart_mart/features/screens/help_screen.dart';
import 'package:recart_mart/features/screens/home_screen.dart';
import 'package:recart_mart/features/screens/order_details_screen.dart';
import 'package:recart_mart/features/screens/products_screen.dart';
import 'package:recart_mart/features/screens/settings_screen.dart';
import 'package:recart_mart/models/order.dart';
import 'package:recart_mart/services/addresses_service.dart';
import 'package:recart_mart/services/cart_service.dart';
import 'package:recart_mart/services/coupon_service.dart';
import 'package:recart_mart/services/favorites_service.dart';
import 'package:recart_mart/services/listings_service.dart';
import 'package:recart_mart/services/orders_service.dart';
import 'package:recart_mart/services/recently_viewed_service.dart';
import 'package:recart_mart/services/settings_service.dart';

Order makeOrder({
  String status = 'Processing',
  int discount = 0,
  String? couponCode,
}) {
  return Order(
    id: 'RM-TEST-1',
    date: DateTime(2026, 12, 20),
    items: const [
      OrderItem(
        productId: '11',
        name: 'Recycled Tote Bag',
        price: 349,
        quantity: 2,
      ),
    ],
    subtotal: 698,
    discount: discount,
    couponCode: couponCode,
    deliveryFee: 60,
    total: 698 - discount + 60,
    paymentMethod: 'Cash on Delivery',
    customerName: 'Nour Test',
    phone: '01012345678',
    address: '12 Nile Street',
    city: 'Cairo',
    status: status,
    paymentStatus: 'Pay on Delivery',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    CartService.items.value = <String, int>{};
    FavoritesService.favoriteIds.value = <String>{};
    ListingsService.userProducts.value = [];
    ListingsService.remoteProducts.value = [];
    OrdersService.orders.value = [];
    AddressesService.addresses.value = [];
    RecentlyViewedService.productIds.value = [];
    SettingsService.notificationsEnabled.value = true;
  });

  Future<void> pumpPhone(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pump();
    expect(tester.takeException(), isNull);
  }

  Finder verticalScrollable() =>
      find
          .byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          )
          .first;

  /// Scrolls the main list until [finder] is built, then centres it.
  /// (Drags can be absorbed by text fields, so jump the position.)
  Future<void> scrollToFinder(WidgetTester tester, Finder finder) async {
    final state = tester.state<ScrollableState>(verticalScrollable());
    for (var i = 0; i < 12 && finder.evaluate().isEmpty; i++) {
      final target = (i + 1) * 300.0;
      state.position.jumpTo(target.clamp(0, state.position.maxScrollExtent));
      await tester.pump(const Duration(milliseconds: 60));
    }
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.4);
    await tester.pump();
  }

  group('coupon service', () {
    test('RECART10 is 10% off capped at EGP 500', () {
      final small = CouponService.evaluate(
        code: 'RECART10',
        subtotal: 1000,
        conditions: ['New'],
      );
      expect(small.isValid, isTrue);
      expect(small.discount, 100);

      final capped = CouponService.evaluate(
        code: ' recart10 ',
        subtotal: 10999,
        conditions: ['New'],
      );
      expect(capped.isValid, isTrue);
      expect(capped.code, 'RECART10');
      expect(capped.discount, 500);
    });

    test('GREEN15 is 15% off capped at EGP 750 with an eco item', () {
      for (final condition in ['Used', 'Refurbished', 'Recycled']) {
        final result = CouponService.evaluate(
          code: 'GREEN15',
          subtotal: 1000,
          conditions: ['New', condition],
        );
        expect(result.isValid, isTrue, reason: condition);
        expect(result.discount, 150);
      }
      final capped = CouponService.evaluate(
        code: 'GREEN15',
        subtotal: 20000,
        conditions: ['Used'],
      );
      expect(capped.discount, 750);
    });

    test('GREEN15 is rejected for a New-only cart', () {
      final result = CouponService.evaluate(
        code: 'GREEN15',
        subtotal: 10999,
        conditions: ['New'],
      );
      expect(result.isValid, isFalse);
      expect(result.discount, 0);
      expect(result.error, contains('Used, Refurbished or Recycled'));
    });

    test('unknown and empty codes are rejected with an error', () {
      final unknown = CouponService.evaluate(
        code: 'NOPE50',
        subtotal: 1000,
        conditions: ['Used'],
      );
      expect(unknown.isValid, isFalse);
      expect(unknown.error, contains('not valid'));

      final empty = CouponService.evaluate(
        code: '  ',
        subtotal: 1000,
        conditions: ['Used'],
      );
      expect(empty.isValid, isFalse);
      expect(empty.error, isNotNull);
    });
  });

  group('addresses service', () {
    test('first address becomes default, setDefault and delete keep '
        'exactly one default, and everything persists', () async {
      final home = await AddressesService.add(
        label: 'Home',
        name: 'Nour Test',
        phone: '01012345678',
        address: '12 Nile Street',
        city: 'Cairo',
      );
      expect(home.isDefault, isTrue);
      expect(AddressesService.defaultAddress?.id, home.id);

      final work = await AddressesService.add(
        label: 'Work',
        name: 'Nour Test',
        phone: '01112345678',
        address: '5 Office Road',
        city: 'Giza',
      );
      expect(AddressesService.defaultAddress?.id, home.id);

      await AddressesService.setDefault(work.id);
      expect(AddressesService.defaultAddress?.id, work.id);
      expect(
        AddressesService.addresses.value.where((a) => a.isDefault).length,
        1,
      );

      // Deleting the default promotes the remaining address.
      await AddressesService.delete(work.id);
      expect(AddressesService.defaultAddress?.id, home.id);

      // Persisted: a fresh load restores the same list.
      AddressesService.addresses.value = [];
      await AddressesService.load();
      expect(AddressesService.addresses.value.length, 1);
      expect(AddressesService.defaultAddress?.label, 'Home');
    });

    test('saveFromCheckout does not duplicate the same address', () async {
      await AddressesService.saveFromCheckout(
        label: 'Home',
        name: 'Nour Test',
        phone: '01012345678',
        address: '12 Nile Street',
        city: 'Cairo',
      );
      await AddressesService.saveFromCheckout(
        label: 'Home again',
        name: 'Nour Test',
        phone: '01012345678',
        address: '12 nile street',
        city: 'cairo',
      );
      expect(AddressesService.addresses.value.length, 1);
    });
  });

  group('recently viewed service', () {
    test(
      'dedupes, most recent first, capped at 10, persists, clears',
      () async {
        await RecentlyViewedService.record('1');
        await RecentlyViewedService.record('2');
        await RecentlyViewedService.record('1');
        expect(RecentlyViewedService.productIds.value, ['1', '2']);

        for (var i = 3; i <= 14; i++) {
          await RecentlyViewedService.record('$i');
        }
        expect(RecentlyViewedService.productIds.value.length, 10);
        expect(RecentlyViewedService.productIds.value.first, '14');
        expect(RecentlyViewedService.productIds.value, isNot(contains('1')));

        RecentlyViewedService.productIds.value = [];
        await RecentlyViewedService.load();
        expect(RecentlyViewedService.productIds.value.first, '14');

        await RecentlyViewedService.clear();
        expect(RecentlyViewedService.productIds.value, isEmpty);
        await RecentlyViewedService.load();
        expect(RecentlyViewedService.productIds.value, isEmpty);
      },
    );
  });

  group('order discount', () {
    test('old order JSON without discount still loads (back-compat)', () {
      final order = Order.fromJson({
        'id': 'RM-OLD',
        'date': '2026-12-01T10:00:00.000',
        'items': [
          {
            'productId': '11',
            'name': 'Recycled Tote Bag',
            'price': 349,
            'quantity': 1,
          },
        ],
        'subtotal': 349,
        'deliveryFee': 60,
        'total': 409,
        'paymentMethod': 'Cash on Delivery',
        'customerName': 'Nour Test',
        'phone': '01012345678',
        'address': '12 Nile Street',
        'city': 'Cairo',
      });
      expect(order.discount, 0);
      expect(order.couponCode, isNull);
      expect(order.total, 409);
    });

    test('discount and coupon round-trip through JSON', () {
      final order = makeOrder(discount: 105, couponCode: 'GREEN15');
      final restored = Order.fromJson(order.toJson());
      expect(restored.discount, 105);
      expect(restored.couponCode, 'GREEN15');
      expect(restored.total, 698 - 105 + 60);
    });

    test(
      'placeOrder computes total = subtotal - discount + delivery',
      () async {
        await CartService.add('11', quantity: 2); // 2 x EGP 349 = 698
        final order = await OrdersService.placeOrder(
          paymentMethod: 'Cash on Delivery',
          customerName: 'Nour Test',
          phone: '01012345678',
          address: '12 Nile Street',
          city: 'Cairo',
          discount: 105,
          couponCode: 'GREEN15',
        );
        expect(order.subtotal, 698);
        expect(order.discount, 105);
        expect(order.couponCode, 'GREEN15');
        expect(order.deliveryFee, 60);
        expect(order.total, 653);
      },
    );
  });

  test('settings notifications toggle persists', () async {
    await SettingsService.setNotificationsEnabled(false);
    SettingsService.notificationsEnabled.value = true;
    await SettingsService.load();
    expect(SettingsService.notificationsEnabled.value, isFalse);
  });

  test('order timeline step mapping for every status', () {
    expect(OrderDetailsScreen.currentStepFor('Payment Pending'), 1);
    expect(OrderDetailsScreen.currentStepFor('Processing'), 1);
    expect(OrderDetailsScreen.currentStepFor('Shipped'), 2);
    expect(OrderDetailsScreen.currentStepFor('Delivered'), 3);
    expect(OrderDetailsScreen.currentStepFor('Something Else'), 1);
  });

  testWidgets('addresses screen lists, sets default, adds with validation', (
    tester,
  ) async {
    await AddressesService.add(
      label: 'Home',
      name: 'Nour Test',
      phone: '01012345678',
      address: '12 Nile Street',
      city: 'Cairo',
    );
    await AddressesService.add(
      label: 'Work',
      name: 'Nour Test',
      phone: '01112345678',
      address: '5 Office Road',
      city: 'Giza',
    );
    await pumpPhone(tester, const AddressesScreen());
    // 'Home' is also the bottom-nav tab label.
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);

    await scrollToFinder(tester, find.text('Set as Default'));
    await tester.tap(find.text('Set as Default'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(AddressesService.defaultAddress?.label, 'Work');
    await tester.pump(const Duration(seconds: 5));

    // Add a new address; an invalid Egyptian mobile is rejected.
    await tester.tap(find.text('Add New Address'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(find.widgetWithText(TextFormField, 'Label'), 'Mum');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Nour Test',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Address'),
      '9 Palm Street',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'City'),
      'Alexandria',
    );
    await tester.tap(find.text('Save Address'));
    await tester.pump();
    expect(
      find.text('Enter an Egyptian mobile number (01xxxxxxxxx)'),
      findsOneWidget,
    );
    expect(AddressesService.addresses.value.length, 2);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '01212345678',
    );
    await tester.tap(find.text('Save Address'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(AddressesService.addresses.value.length, 3);
    expect(find.text('Mum'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('help screen shows about, tagline and FAQ answers', (
    tester,
  ) async {
    await pumpPhone(tester, const HelpScreen());
    expect(find.text('About ReCart Mart'), findsOneWidget);
    expect(find.text('Buy • Sell • Recycle'), findsOneWidget);

    final question = find.text(
      'What do New, Used, Refurbished and Recycled mean?',
    );
    await tester.scrollUntilVisible(
      question,
      200,
      scrollable: verticalScrollable(),
    );
    await tester.tap(question);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Refurbished: checked'), findsOneWidget);
  });

  testWidgets('order details shows timeline, estimate, discount, buy again', (
    tester,
  ) async {
    final order = makeOrder(discount: 105, couponCode: 'GREEN15');
    await pumpPhone(tester, OrderDetailsScreen(order: order));

    for (final step in OrderDetailsScreen.steps) {
      // 'Processing' is also the status badge at the top.
      expect(find.text(step), findsWidgets);
    }
    // Ordered 20/12/2026, estimated delivery is +3 days.
    expect(
      find.textContaining('Estimated delivery: 23/12/2026'),
      findsOneWidget,
    );
    expect(find.text('Discount (GREEN15)'), findsOneWidget);
    expect(find.text('- EGP 105'), findsOneWidget);
    expect(find.text('12 Nile Street, Cairo\n01012345678'), findsOneWidget);

    final buyAgain = find.text('Buy Again');
    await tester.scrollUntilVisible(
      buyAgain,
      200,
      scrollable: verticalScrollable(),
    );
    await tester.tap(buyAgain);
    await tester.pump();
    expect(CartService.quantityOf('11'), 2);
    expect(find.textContaining('added to your cart'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('cancelled order shows a cancelled note, no estimate', (
    tester,
  ) async {
    await pumpPhone(
      tester,
      OrderDetailsScreen(order: makeOrder(status: 'Cancelled')),
    );
    expect(find.text('This order was cancelled.'), findsOneWidget);
    expect(find.textContaining('Estimated delivery'), findsNothing);
  });

  testWidgets('checkout applies GREEN15 and discounts the total', (
    tester,
  ) async {
    await CartService.add('11'); // Recycled, EGP 349 + 60 delivery
    await pumpPhone(tester, const CheckoutScreen());
    expect(find.text('EGP 409'), findsWidgets);

    await tester.enterText(
      find.widgetWithText(TextField, 'Coupon Code'),
      'GREEN15',
    );
    await tester.tap(find.text('Apply'));
    await tester.pump();

    // 15% of 349 = 52; total 349 - 52 + 60 = 357.
    expect(find.textContaining('GREEN15 applied'), findsOneWidget);
    expect(find.text('Discount (GREEN15)'), findsOneWidget);
    expect(find.text('- EGP 52'), findsOneWidget);

    final placeOrder = find.textContaining('Place Order');
    await tester.scrollUntilVisible(
      placeOrder,
      200,
      scrollable: verticalScrollable(),
    );
    expect(find.text('Place Order • EGP 357'), findsOneWidget);

    // Removing the coupon restores the full total.
    await tester.scrollUntilVisible(
      find.text('Remove'),
      -200,
      scrollable: verticalScrollable(),
    );
    await tester.tap(find.text('Remove'));
    await tester.pump();
    expect(find.text('Discount (GREEN15)'), findsNothing);
  });

  testWidgets('checkout rejects GREEN15 for New-only and bad codes', (
    tester,
  ) async {
    await CartService.add('19'); // New AirPods, EGP 10,999
    await pumpPhone(tester, const CheckoutScreen());

    await tester.enterText(
      find.widgetWithText(TextField, 'Coupon Code'),
      'GREEN15',
    );
    await tester.tap(find.text('Apply'));
    await tester.pump();
    expect(find.textContaining('needs at least one Used'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Coupon Code'),
      'NOPE',
    );
    await tester.tap(find.text('Apply'));
    await tester.pump();
    expect(find.text('This coupon code is not valid.'), findsOneWidget);

    // RECART10 caps at EGP 500: 10,999 - 500 + free delivery.
    await tester.enterText(
      find.widgetWithText(TextField, 'Coupon Code'),
      'RECART10',
    );
    await tester.tap(find.text('Apply'));
    await tester.pump();
    expect(find.text('- EGP 500'), findsOneWidget);
    final placeOrder = find.textContaining('Place Order');
    await tester.scrollUntilVisible(
      placeOrder,
      200,
      scrollable: verticalScrollable(),
    );
    expect(find.text('Place Order • EGP 10,499'), findsOneWidget);
  });

  testWidgets('checkout prefills default address and can switch saved one', (
    tester,
  ) async {
    await AddressesService.add(
      label: 'Home',
      name: 'Nour Home',
      phone: '01012345678',
      address: '12 Nile Street',
      city: 'Cairo',
    );
    await AddressesService.add(
      label: 'Work',
      name: 'Nour Work',
      phone: '01112345678',
      address: '5 Office Road',
      city: 'Giza',
    );
    await CartService.add('11');
    await pumpPhone(tester, const CheckoutScreen());

    // The saved-address row sits below the summary/promo sections
    // in a lazy list: scroll until it is built.
    await scrollToFinder(tester, find.textContaining('Saved address: Home'));
    expect(find.textContaining('Saved address: Home'), findsOneWidget);
    final nameField = tester.widget<TextFormField>(
      find.widgetWithText(TextFormField, 'Full Name'),
    );
    expect(nameField.controller?.text, 'Nour Home');

    await tester.tap(find.text('Change'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Work'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final updatedName = tester.widget<TextFormField>(
      find.widgetWithText(TextFormField, 'Full Name'),
    );
    expect(updatedName.controller?.text, 'Nour Work');
    expect(find.textContaining('Saved address: Work'), findsOneWidget);
  });

  testWidgets('products price filter narrows the count', (tester) async {
    await pumpPhone(
      tester,
      const ProductsScreen(condition: 'All', category: 'All'),
    );
    expect(find.text('${sampleProducts.length} items'), findsOneWidget);

    await tester.tap(find.text('EGP Under 1,000'));
    await tester.pump();
    final expected = sampleProducts.where((p) => p.price < 1000).length;
    expect(expected, greaterThan(0));
    expect(find.text('$expected items'), findsOneWidget);
  });

  testWidgets('home shows recently viewed after viewing products', (
    tester,
  ) async {
    await RecentlyViewedService.record('11');
    await pumpPhone(tester, const HomeScreen());
    final section = find.text('Recently Viewed');
    await tester.scrollUntilVisible(
      section,
      300,
      scrollable: verticalScrollable(),
    );
    expect(section, findsOneWidget);
    expect(find.text('Recycled Tote Bag'), findsWidgets);
  });

  testWidgets('settings toggles notifications and clears history', (
    tester,
  ) async {
    await RecentlyViewedService.record('11');
    await pumpPhone(tester, const SettingsScreen());
    expect(find.text('Version 1.0.0'), findsOneWidget);
    expect(find.text('1 product(s) in your history'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(SettingsService.notificationsEnabled.value, isFalse);
    await tester.pump(const Duration(seconds: 5));

    await tester.tap(find.text('Clear Recently Viewed'));
    await tester.pump();
    expect(RecentlyViewedService.productIds.value, isEmpty);
    expect(find.text('Nothing viewed yet'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });
}
