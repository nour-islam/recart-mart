import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recart_mart/features/screens/account_screen.dart';
import 'package:recart_mart/features/screens/auth_screens.dart';
import 'package:recart_mart/features/screens/sell_screen.dart';
import 'package:recart_mart/features/screens/splash_screen.dart';
import 'package:recart_mart/services/auth_service.dart';
import 'package:recart_mart/services/firebase_service.dart';
import 'package:recart_mart/services/listings_service.dart';

Future<void> pumpPhone(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(key: UniqueKey(), home: screen));
  await tester.pump();
}

void resetAuth() {
  AuthService.currentUser = null;
  AuthService.currentUserName = null;
  AuthService.currentUserId = null;
  AuthService.currentStoreName = null;
  AuthService.currentRole = UserRole.customer;
  AuthService.roleNotifier.value = UserRole.customer;
  ListingsService.userProducts.value = [];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    FirebaseService.debugSetAvailable(false);
    resetAuth();
  });

  group('persistent session + roles (local fallback)', () {
    test(
      'seller register persists: reopening restores seller session',
      () async {
        final error = await AuthService.register(
          name: 'Nour Islam',
          email: 'seller@example.com',
          password: 'secret1',
          role: UserRole.seller,
          storeName: 'Nour Store',
        );
        expect(error, isNull);
        expect(AuthService.isSeller, isTrue);
        expect(AuthService.storeName, 'Nour Store');

        // Simulate closing and reopening the app.
        resetAuth();
        await AuthService.load();
        expect(AuthService.isSignedIn, isTrue);
        expect(AuthService.currentRole, UserRole.seller);
        expect(AuthService.storeName, 'Nour Store');
      },
    );

    test('existing account without role defaults to customer', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'auth_email': 'old@example.com',
        'auth_name': 'Old User',
      });
      await AuthService.load();
      expect(AuthService.isSignedIn, isTrue);
      expect(AuthService.currentRole, UserRole.customer);
    });

    test('login with wrong account type is rejected with guidance', () async {
      await AuthService.register(
        name: 'Nour Islam',
        email: 'seller@example.com',
        password: 'secret1',
        role: UserRole.seller,
        storeName: 'Nour Store',
      );
      await AuthService.logout();

      final error = await AuthService.login(
        email: 'seller@example.com',
        password: 'secret1',
        role: UserRole.customer,
      );
      expect(error, contains('registered as a Seller'));
      expect(AuthService.isSignedIn, isFalse);

      final ok = await AuthService.login(
        email: 'seller@example.com',
        password: 'secret1',
        role: UserRole.seller,
      );
      expect(ok, isNull);
      expect(AuthService.isSeller, isTrue);
    });

    test('become seller switch persists; logout clears session', () async {
      await AuthService.register(
        name: 'Nour Islam',
        email: 'nour@example.com',
        password: 'secret1',
      );
      expect(AuthService.currentRole, UserRole.customer);

      await AuthService.switchRole(UserRole.seller, storeName: 'Nour Store');
      resetAuth();
      await AuthService.load();
      expect(AuthService.currentRole, UserRole.seller);
      expect(AuthService.storeName, 'Nour Store');

      await AuthService.logout();
      resetAuth();
      await AuthService.load();
      expect(AuthService.isSignedIn, isFalse);
    });
  });

  group('customer vs seller UI', () {
    testWidgets('choice screen leads to two different login pages', (
      tester,
    ) async {
      await pumpPhone(tester, const WelcomeChoiceScreen());
      expect(find.byKey(const ValueKey('choice-customer')), findsOneWidget);
      expect(find.byKey(const ValueKey('choice-seller')), findsOneWidget);
      expect(find.textContaining("I'm a Customer"), findsOneWidget);
      expect(find.textContaining("I'm a Seller"), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('choice-customer')));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back, shopper'), findsOneWidget);
      expect(find.text('Login & Start Shopping'), findsOneWidget);
      expect(find.text('SELLER CENTER'), findsNothing);
      // No toggle on the page itself; switching is a link to the
      // other page.
      expect(find.byKey(const ValueKey('role-seller')), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Are you a seller? Seller Login'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Are you a seller? Seller Login'));
      await tester.pumpAndSettle();
      expect(find.text('SELLER CENTER'), findsOneWidget);
      expect(find.text('Welcome back, seller'), findsOneWidget);
      expect(find.text('Login to Seller Center'), findsOneWidget);
      expect(find.text('Welcome back, shopper'), findsNothing);
    });

    testWidgets('customer and seller register pages are different', (
      tester,
    ) async {
      await pumpPhone(tester, const CustomerRegisterScreen());
      expect(find.text('Create your shopping account'), findsOneWidget);
      expect(find.text('Store Name'), findsNothing);
      expect(find.text('Create Customer Account'), findsOneWidget);

      await pumpPhone(tester, const SellerRegisterScreen());
      expect(find.text('SELLER CENTER'), findsOneWidget);
      expect(find.text('Open your store'), findsOneWidget);
      expect(find.text('Store Name'), findsOneWidget);
      expect(find.text('Create Seller Account'), findsOneWidget);
    });

    testWidgets('wrong login page is rejected with page guidance', (
      tester,
    ) async {
      await AuthService.register(
        name: 'Nour Islam',
        email: 'seller@example.com',
        password: 'secret1',
        role: UserRole.seller,
        storeName: 'Nour Store',
      );
      await AuthService.logout();

      await pumpPhone(tester, const CustomerLoginScreen());
      await tester.enterText(
        find.byType(TextField).first,
        'seller@example.com',
      );
      await tester.enterText(find.byType(TextField).at(1), 'secret1');
      await tester.tap(find.text('Login & Start Shopping'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.textContaining('use the Seller login page'), findsOneWidget);
      expect(AuthService.isSignedIn, isFalse);
    });

    testWidgets('customer sees Become a Seller, seller sees dashboard', (
      tester,
    ) async {
      await AuthService.register(
        name: 'Nour Islam',
        email: 'nour@example.com',
        password: 'secret1',
      );
      await pumpPhone(tester, const SellScreen());
      expect(find.text('Become a Seller'), findsWidgets);
      await tester.scrollUntilVisible(
        find.text('Open My Store'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Open My Store'), findsOneWidget);
      expect(find.text('Publish Product'), findsNothing);

      await AuthService.switchRole(UserRole.seller, storeName: 'Nour Store');
      await pumpPhone(tester, const SellScreen());
      expect(find.text('Seller Dashboard'), findsOneWidget);
      expect(find.text('Nour Store'), findsOneWidget);
      expect(find.byKey(const ValueKey('role-badge-seller')), findsOneWidget);
      expect(find.text('Add Product'), findsOneWidget);
      expect(find.text('View Store'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('No listings yet'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('No listings yet'), findsOneWidget);
    });

    testWidgets('account shows role badge and become-seller action', (
      tester,
    ) async {
      await AuthService.register(
        name: 'Nour Islam',
        email: 'nour@example.com',
        password: 'secret1',
      );
      await pumpPhone(tester, const AccountScreen());
      expect(find.byKey(const ValueKey('role-badge-customer')), findsOneWidget);
      expect(find.text('Become a Seller'), findsOneWidget);
    });

    testWidgets('splash goes straight in when signed in, login when out', (
      tester,
    ) async {
      await AuthService.register(
        name: 'Nour Islam',
        email: 'seller@example.com',
        password: 'secret1',
        role: UserRole.seller,
        storeName: 'Nour Store',
      );
      await pumpPhone(tester, const SplashScreen());
      await tester.tap(find.byType(GestureDetector).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      // Seller lands on the normal Home like a buyer, with a store
      // badge; the Dashboard is one tap away on its bottom tab.
      expect(find.text('Buy New. Buy Used.\nChoose Smart.'), findsOneWidget);
      expect(find.byKey(const ValueKey('home-seller-badge')), findsOneWidget);
      expect(find.text('Seller • Nour Store'), findsOneWidget);
      expect(find.text('Seller Dashboard'), findsNothing);
      expect(find.text('Welcome! How will you use Recart mart?'), findsNothing);
      await tester.tap(find.text('Dashboard'));
      await tester.pumpAndSettle();
      expect(find.text('Seller Dashboard'), findsOneWidget);

      await AuthService.logout();
      await pumpPhone(tester, const SplashScreen());
      await tester.tap(find.byType(GestureDetector).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.text('Welcome! How will you use Recart mart?'),
        findsOneWidget,
      );
    });
  });
}
