import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recart_mart/data/products_data.dart';
import 'package:recart_mart/features/screens/payment_screen.dart';
import 'package:recart_mart/services/auth_service.dart';
import 'package:recart_mart/services/firebase_service.dart';
import 'package:recart_mart/services/firestore_service.dart';
import 'package:recart_mart/services/payment_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    FirebaseService.debugSetAvailable(false);
  });

  group('Firebase fallback (demo mode)', () {
    test(
      'unconfigured Firebase does not crash and reports demo mode',
      () async {
        final available = await FirebaseService.initialize();
        expect(available, isFalse);
        expect(FirebaseService.modeLabel, contains('demo'));
      },
    );

    test('Firestore calls are safe no-ops in demo mode', () async {
      expect(await FirestoreService.fetchProducts(), isEmpty);
      expect(await FirestoreService.seedCatalogue(), 0);
      expect(await FirestoreService.fetchWishlist(), isEmpty);
      expect(await FirestoreService.fetchMyOrders(), isEmpty);
    });

    test('local demo auth registers, persists session and logs out', () async {
      final error = await AuthService.register(
        name: 'Nour Islam',
        email: 'nour@example.com',
        password: 'secret123',
      );
      expect(error, isNull);
      expect(AuthService.isSignedIn, isTrue);
      expect(AuthService.displayName, 'Nour Islam');

      AuthService.currentUser = null;
      AuthService.currentUserName = null;
      await AuthService.load();
      expect(AuthService.currentUser, 'nour@example.com');

      await AuthService.logout();
      expect(AuthService.isSignedIn, isFalse);
    });

    test('product Firestore mapping keeps condition x category', () {
      final product = sampleProducts.firstWhere(
        (p) => p.condition == 'Used' && p.category == 'Electronics',
      );
      final map = FirestoreService.productToMap(product, seeded: true);
      final restored = FirestoreService.productFromMap(product.id, map);
      expect(restored.condition, 'Used');
      expect(restored.category, 'Electronics');
      expect(restored.price, product.price);
      expect(map['seeded'], isTrue);
    });
  });

  group('Paymob test-mode payment', () {
    test('live mode is off without dart-defines', () {
      expect(PaymentService.isLiveConfigured, isFalse);
      expect(PaymentService.modeLabel, contains('Test Mode'));
    });

    test('Paymob sandbox cards pass validation', () {
      for (final card in PaymentService.testSuccessCards) {
        expect(
          PaymentService.validateTestCard(
            number: card,
            expiry: '01/39',
            cvc: '123',
            holder: 'Nour Islam',
          ),
          isNull,
          reason: card,
        );
      }
    });

    test('invalid and expired cards are rejected', () {
      expect(
        PaymentService.validateTestCard(
          number: '1234567890123456',
          expiry: '01/39',
          cvc: '123',
          holder: 'Nour Islam',
        ),
        isNotNull,
      );
      expect(
        PaymentService.validateTestCard(
          number: '5123456789012346',
          expiry: '01/20',
          cvc: '123',
          holder: 'Nour Islam',
        ),
        contains('expired'),
      );
    });

    test(
      'test payment approves success card and declines decline card',
      () async {
        final ok = await PaymentService.payTestMode(
          cardNumber: '5123 4567 8901 2346',
          amountEgp: 500,
          orderReference: 'RM-1',
        );
        expect(ok.success, isTrue);
        expect(ok.status, 'Paid (Test Mode)');

        final declined = await PaymentService.payTestMode(
          cardNumber: PaymentService.testDeclineCard,
          amountEgp: 500,
          orderReference: 'RM-2',
        );
        expect(declined.success, isFalse);
        expect(declined.status, contains('Declined'));
      },
    );
  });

  testWidgets('payment screen is clearly labelled Test Mode', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: PaymentScreen(
          amountEgp: 409,
          orderReference: 'RM-TEST',
          customerName: 'Nour Islam',
          email: 'nour@example.com',
          phone: '01012345678',
          city: 'Cairo',
        ),
      ),
    );
    await tester.pump();
    expect(find.textContaining('TEST MODE'), findsOneWidget);
    expect(find.textContaining('5123 4567 8901 2346'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
