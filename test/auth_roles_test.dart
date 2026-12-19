import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recart_mart/features/screens/account_screen.dart';
import 'package:recart_mart/features/screens/login_screen.dart';
import 'package:recart_mart/features/screens/register_screen.dart';
import 'package:recart_mart/features/screens/sell_screen.dart';
import 'package:recart_mart/features/screens/splash_screen.dart';
import 'package:recart_mart/services/auth_service.dart';
import 'package:recart_mart/services/firebase_service.dart';
import 'package:recart_mart/services/listings_service.dart';

Future<void> pumpPhone(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: screen));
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
    testWidgets('login and register show Customer/Seller selector', (
      tester,
    ) async {
      await pumpPhone(tester, const LoginScreen());
      expect(find.byKey(const ValueKey('role-customer')), findsOneWidget);
      expect(find.byKey(const ValueKey('role-seller')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('role-seller')));
      await tester.pump();
      expect(find.text('Login as Seller'), findsOneWidget);

      await pumpPhone(tester, const RegisterScreen());
      expect(find.byKey(const ValueKey('role-seller')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('role-seller')));
      await tester.pump();
      expect(find.text('Store Name'), findsOneWidget);
      expect(find.text('Create Seller Account'), findsOneWidget);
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
      expect(find.text('Seller Dashboard'), findsOneWidget);
      expect(find.text('Welcome Back'), findsNothing);

      await AuthService.logout();
      await pumpPhone(tester, const SplashScreen());
      await tester.tap(find.byType(GestureDetector).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Welcome Back'), findsOneWidget);
    });
  });
}
