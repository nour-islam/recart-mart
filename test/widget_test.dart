import 'package:flutter_test/flutter_test.dart';

import 'package:recart_mart/main.dart';

void main() {
  testWidgets('App starts on splash and moves to login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RecartMart());

    // Splash screen shows the brand tagline.
    expect(find.text('Buy  •  Sell  •  Recycle'), findsOneWidget);
    expect(find.text('A smarter choice'), findsOneWidget);

    // After the splash delay the login screen appears.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Login as Customer'), findsOneWidget);
  });
}
