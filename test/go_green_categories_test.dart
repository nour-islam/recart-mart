import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recart_mart/data/products_data.dart';
import 'package:recart_mart/features/screens/categories_screen.dart';
import 'package:recart_mart/features/screens/go_green_screen.dart';
import 'package:recart_mart/services/listings_service.dart';

Future<void> pumpPhone(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(key: UniqueKey(), home: screen));
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    ListingsService.userProducts.value = [];
    ListingsService.remoteProducts.value = [];
  });

  testWidgets('categories has no Popular Brands section', (tester) async {
    await pumpPhone(tester, const CategoriesScreen());
    await tester.scrollUntilVisible(
      find.textContaining('Go Green'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(find.text('Popular Brands'), findsNothing);
    expect(find.text('Samsung'), findsNothing);
    expect(find.text('Sony'), findsNothing);
    expect(find.text('Nike'), findsNothing);
    // The Go Green banner explains itself now.
    expect(
      find.textContaining('Shop recycled & pre-loved items'),
      findsOneWidget,
    );
  });

  testWidgets('go green page explains purpose with live counts', (
    tester,
  ) async {
    final recycledCount =
        sampleProducts.where((p) => p.condition == 'Recycled').length;
    final usedCount = sampleProducts.where((p) => p.condition == 'Used').length;
    expect(recycledCount, greaterThan(0));

    await pumpPhone(tester, const GoGreenScreen());
    expect(find.textContaining('Go Green'), findsWidgets);
    expect(
      find.textContaining('instead of throwing things away'),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('go-green-recycled-count')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('go-green-used-count')), findsOneWidget);
    expect(find.text('$recycledCount'), findsOneWidget);
    expect(find.text('$usedCount'), findsOneWidget);
    expect(find.text('Recycled products'), findsOneWidget);
    expect(find.text('Browse Recycled by Category'), findsOneWidget);
    expect(find.textContaining('Electronics ('), findsOneWidget);

    // Real recycled products with the Recycled badge are listed.
    await tester.scrollUntilVisible(
      find.text('Recycled Products'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(find.text('Recycled'), findsWidgets);

    // Sell CTA exists further down (no dead end).
    await tester.scrollUntilVisible(
      find.text('Sell Your Used Item'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Sell Your Used Item'), findsOneWidget);
  });

  testWidgets('go green category chip opens recycled products filtered', (
    tester,
  ) async {
    await pumpPhone(tester, const GoGreenScreen());
    final chip = find.textContaining('Electronics (');
    await tester.scrollUntilVisible(
      chip,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(find.text('Recycled Electronics products'), findsOneWidget);
  });

  testWidgets('categories go green banner opens go green page', (tester) async {
    await pumpPhone(tester, const CategoriesScreen());
    final banner = find.textContaining('Shop recycled & pre-loved items');
    await tester.scrollUntilVisible(
      banner,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(banner);
    await tester.pumpAndSettle();
    expect(find.text('Browse Recycled by Category'), findsOneWidget);
  });
}
