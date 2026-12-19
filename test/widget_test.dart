import 'package:flutter_test/flutter_test.dart';

import 'package:recart_mart/main.dart';

void main() {
  testWidgets('App starts on splash and moves to customer/seller choice', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RecartMart());

    // Splash screen shows the brand tagline.
    expect(find.text('Buy  •  Sell  •  Recycle'), findsOneWidget);
    expect(find.text('A smarter choice'), findsOneWidget);

    // After the splash delay the customer/seller choice appears.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(find.text('Welcome! How will you use Recart mart?'), findsOneWidget);
    expect(find.textContaining("I'm a Customer"), findsOneWidget);
    expect(find.textContaining("I'm a Seller"), findsOneWidget);
  });
}
