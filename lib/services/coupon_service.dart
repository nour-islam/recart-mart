/// Result of checking a promo code against a cart.
class CouponResult {
  /// Normalized (trimmed, upper-case) code that was checked.
  final String code;

  /// Discount in EGP to subtract from the subtotal (0 when invalid).
  final int discount;

  /// Why the code cannot be used, or null when it is valid.
  final String? error;

  const CouponResult({required this.code, this.discount = 0, this.error});

  bool get isValid => error == null;
}

/// Promo codes for checkout.
///
/// - `RECART10`: 10% off the subtotal, up to EGP 500.
/// - `GREEN15`: 15% off the subtotal, up to EGP 750, when the cart
///   contains at least one Used / Refurbished / Recycled item —
///   a reward for choosing the eco-friendly conditions.
class CouponService {
  static const String recartCode = 'RECART10';
  static const String greenCode = 'GREEN15';

  static const int recartCap = 500;
  static const int greenCap = 750;

  static const Set<String> ecoConditions = {'Used', 'Refurbished', 'Recycled'};

  static CouponResult evaluate({
    required String code,
    required int subtotal,
    required Iterable<String> conditions,
  }) {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) {
      return CouponResult(code: normalized, error: 'Enter a coupon code.');
    }
    if (subtotal <= 0) {
      return CouponResult(
        code: normalized,
        error: 'Add products to your cart before using a coupon.',
      );
    }

    switch (normalized) {
      case recartCode:
        return CouponResult(
          code: normalized,
          discount: _percentOff(subtotal, 10, recartCap),
        );
      case greenCode:
        final hasEcoItem = conditions.any(ecoConditions.contains);
        if (!hasEcoItem) {
          return CouponResult(
            code: normalized,
            error:
                'GREEN15 needs at least one Used, Refurbished or '
                'Recycled item in your cart.',
          );
        }
        return CouponResult(
          code: normalized,
          discount: _percentOff(subtotal, 15, greenCap),
        );
      default:
        return CouponResult(
          code: normalized,
          error: 'This coupon code is not valid.',
        );
    }
  }

  static int _percentOff(int subtotal, int percent, int cap) {
    final discount = (subtotal * percent) ~/ 100;
    if (discount > cap) return cap;
    if (discount > subtotal) return subtotal;
    return discount;
  }
}
