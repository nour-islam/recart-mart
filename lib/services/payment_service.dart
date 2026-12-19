import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

/// Card payments via Paymob (Egypt).
///
/// Two modes, never confused in the UI:
///  * TEST MODE (default, graduation demo): an in-app test-card form.
///    No real money moves, no card data leaves the device, and the
///    order is marked "Paid (Test Mode)".
///  * LIVE MODE: only when the app is built with
///      --dart-define=RECART_API_URL=https://your-backend.example.com
///      --dart-define=PAYMOB_PUBLIC_KEY=egy_pk_live_...
///    The backend (which alone holds the Paymob secret key) creates a
///    Paymob Intention and returns a client_secret; the app opens
///    Paymob Unified Checkout in the browser. Card numbers are typed
///    on Paymob's page, never in this app and never stored.
///    Final payment truth is the backend webhook, not the redirect.
///
/// See docs/PAYMENT_PAYMOB.md for activation steps and required keys.
class PaymentService {
  static const String _apiUrl = String.fromEnvironment('RECART_API_URL');
  static const String _publicKey = String.fromEnvironment('PAYMOB_PUBLIC_KEY');

  /// True only when a deployed backend + public key are configured.
  static bool get isLiveConfigured =>
      _apiUrl.isNotEmpty && _publicKey.isNotEmpty;

  static String get modeLabel =>
      isLiveConfigured ? 'Paymob (Live)' : 'Card — Test Mode (demo)';

  /// Paymob sandbox cards (official test data).
  static const List<String> testSuccessCards = [
    '5123456789012346', // Mastercard
    '5123450000000008', // Mastercard
    '4111111111111111', // Visa
  ];

  /// Simulated decline card for demonstrating the failure state.
  static const String testDeclineCard = '4000000000000002';

  static String digitsOnly(String value) => value.replaceAll(RegExp(r'\D'), '');

  static bool luhnValid(String number) {
    final digits = digitsOnly(number);
    if (digits.length < 13 || digits.length > 19) return false;
    var sum = 0;
    var doubleDigit = false;
    for (var i = digits.length - 1; i >= 0; i--) {
      var digit = int.parse(digits[i]);
      if (doubleDigit) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }
      sum += digit;
      doubleDigit = !doubleDigit;
    }
    return sum % 10 == 0;
  }

  /// Validate a test-mode card. Returns null when valid, else a message.
  static String? validateTestCard({
    required String number,
    required String expiry, // MM/YY
    required String cvc,
    required String holder,
  }) {
    if (holder.trim().length < 3) return 'Enter the card holder name.';
    if (!luhnValid(number)) return 'Enter a valid card number.';
    final match = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(expiry.trim());
    if (match == null) return 'Expiry must be MM/YY.';
    final month = int.parse(match.group(1)!);
    final year = 2000 + int.parse(match.group(2)!);
    if (month < 1 || month > 12) return 'Expiry month must be 01-12.';
    final now = DateTime.now();
    if (year < now.year || (year == now.year && month < now.month)) {
      return 'This card has expired.';
    }
    if (!RegExp(r'^\d{3,4}$').hasMatch(cvc.trim())) {
      return 'Enter the 3-digit CVC.';
    }
    return null;
  }

  /// Simulate a gateway charge in test mode.
  static Future<PaymentResult> payTestMode({
    required String cardNumber,
    required int amountEgp,
    required String orderReference,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final digits = digitsOnly(cardNumber);
    if (digits == testDeclineCard) {
      return const PaymentResult(
        success: false,
        status: 'Declined (Test Mode)',
        message: 'The test card was declined. Try a Paymob test card.',
      );
    }
    return PaymentResult(
      success: true,
      status: 'Paid (Test Mode)',
      reference: 'TEST-$orderReference',
      message: 'Test payment approved. No real money was charged.',
    );
  }

  /// Live flow: ask our backend to create a Paymob Intention, then open
  /// Unified Checkout. Returns pending because the webhook decides.
  static Future<PaymentResult> payLiveWithPaymob({
    required int amountEgp,
    required String orderReference,
    required String customerName,
    required String email,
    required String phone,
    required String city,
    http.Client? client,
  }) async {
    if (!isLiveConfigured) {
      return const PaymentResult(
        success: false,
        status: 'Not configured',
        message:
            'Live Paymob is not configured. Build with RECART_API_URL '
            'and PAYMOB_PUBLIC_KEY (see docs/PAYMENT_PAYMOB.md).',
      );
    }
    final httpClient = client ?? http.Client();
    try {
      final response = await httpClient.post(
        Uri.parse('$_apiUrl/payments/paymob/intention'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'amountEgp': amountEgp,
          'specialReference': orderReference,
          'customerName': customerName,
          'email': email,
          'phone': phone,
          'city': city,
        }),
      );
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final data = decoded['data'] as Map<String, dynamic>? ?? decoded;
      final clientSecret = data['clientSecret'] as String?;
      final checkoutUrl = data['checkoutUrl'] as String?;
      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          clientSecret == null) {
        return PaymentResult(
          success: false,
          status: 'Gateway error',
          message:
              'Could not start Paymob checkout (HTTP ${response.statusCode}).',
        );
      }
      final url =
          checkoutUrl ??
          'https://eg.checkout.paymob.com/?publicKey=$_publicKey'
              '&clientSecret=$clientSecret';
      final launched = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        return const PaymentResult(
          success: false,
          status: 'Gateway error',
          message: 'Could not open the Paymob checkout page.',
        );
      }
      return PaymentResult(
        success: true,
        pending: true,
        status: 'Payment Pending (Paymob)',
        reference: orderReference,
        message:
            'Complete payment on the Paymob page. Your order is '
            'confirmed once Paymob notifies our server.',
      );
    } catch (error) {
      return PaymentResult(
        success: false,
        status: 'Gateway error',
        message: 'Payment could not start: $error',
      );
    }
  }
}

class PaymentResult {
  final bool success;
  final bool pending;
  final String status;
  final String message;
  final String? reference;

  const PaymentResult({
    required this.success,
    required this.status,
    required this.message,
    this.pending = false,
    this.reference,
  });
}
