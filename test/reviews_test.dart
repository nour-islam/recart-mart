import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recart_mart/data/products_data.dart';
import 'package:recart_mart/features/screens/product_details_screen.dart';
import 'package:recart_mart/models/review.dart';
import 'package:recart_mart/services/auth_service.dart';
import 'package:recart_mart/services/firebase_service.dart';
import 'package:recart_mart/services/reviews_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    FirebaseService.debugSetAvailable(false);
    AuthService.currentUser = null;
    AuthService.currentUserName = null;
    AuthService.currentUserId = null;
    AuthService.currentStoreName = null;
    AuthService.currentRole = UserRole.customer;
    ReviewsService.clearCacheForTest();
  });

  group('reviews service (local fallback)', () {
    test('sample reviews exist for every catalogue product', () {
      for (final product in sampleProducts.take(40)) {
        final samples = ReviewsService.sampleReviews(product);
        expect(samples.length, 3);
        expect(samples.every((r) => r.isSample), isTrue);
        // Deterministic: same product, same reviews.
        expect(
          ReviewsService.sampleReviews(product).map((r) => r.userName),
          samples.map((r) => r.userName),
        );
      }
    });

    test('average and distribution calculation', () {
      ProductReview review(int rating) => ProductReview(
        id: 'r$rating',
        productId: 'p1',
        userId: 'u$rating',
        userName: 'Tester',
        rating: rating,
        comment: 'comment',
        createdAt: DateTime(2026, 12, 19),
      );
      final reviews = [review(5), review(4), review(5), review(1)];
      expect(ReviewsService.averageOf(reviews), closeTo(3.75, 0.001));
      expect(ReviewsService.distributionOf(reviews), [2, 1, 0, 0, 1]);
      expect(ReviewsService.averageOf(const []), 0);
    });

    test('submit saves locally, persists, one review per user', () async {
      await AuthService.register(
        name: 'Nour Islam',
        email: 'nour@example.com',
        password: 'secret1',
      );
      final product = sampleProducts.first;

      final online = await ReviewsService.submit(
        product: product,
        rating: 5,
        comment: 'منتج ممتاز، أنصح بيه جدًا!',
      );
      // Demo mode: saved on device, not online.
      expect(online, isFalse);

      var loaded = await ReviewsService.load(product.id);
      expect(loaded.length, 1);
      expect(loaded.first.rating, 5);
      expect(loaded.first.userName, 'Nour Islam');

      // Submitting again edits instead of duplicating.
      await ReviewsService.submit(
        product: product,
        rating: 4,
        comment: 'لسه كويس بس التوصيل اتأخر شوية.',
      );
      loaded = await ReviewsService.load(product.id);
      expect(loaded.length, 1);
      expect(loaded.first.rating, 4);

      // Real review comes before sample reviews.
      final display = ReviewsService.displayReviews(product, loaded);
      expect(display.first.isSample, isFalse);
      expect(display.length, 4);
    });
  });

  testWidgets('product details shows reviews and write-review flow', (
    tester,
  ) async {
    await AuthService.register(
      name: 'Nour Islam',
      email: 'nour@example.com',
      password: 'secret1',
    );
    final product = sampleProducts.first;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(home: ProductDetailsScreen(product: product)),
    );
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Customer Reviews'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Customer Reviews'), findsOneWidget);
    expect(find.text('3 reviews'), findsOneWidget);
    expect(find.text('Write a Review'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('submit-review-button')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // Validation: no stars yet.
    await tester.ensureVisible(
      find.byKey(const ValueKey('submit-review-button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('submit-review-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('choose a star rating'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('review-star-5')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('review-star-5')));
    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey('review-comment-field')),
      'تجربة ممتازة والمنتج زي الوصف!',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('submit-review-button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('submit-review-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Review appears at the top and count grows.
    expect(find.text('تجربة ممتازة والمنتج زي الوصف!'), findsWidgets);
    // Count grew from 3 sample reviews to 4 with mine on top.
    final real = await ReviewsService.load(product.id);
    expect(ReviewsService.displayReviews(product, real).length, 4);
    expect(real.first.comment, 'تجربة ممتازة والمنتج زي الوصف!');
    expect(find.text('Edit Your Review'), findsOneWidget);
  });
}
