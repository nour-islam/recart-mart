import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/currency.dart';
import '../../services/payment_service.dart';

/// Card payment screen.
///
/// Test Mode (default): clearly labelled demo gateway. Use a Paymob
/// test card, e.g. 5123 4567 8901 2346, expiry 01/39, CVC 123.
/// Decline demo card: 4000 0000 0000 0002.
///
/// Live mode: card details are entered on Paymob Unified Checkout,
/// never in this app (see PaymentService / docs/PAYMENT_PAYMOB.md).
class PaymentScreen extends StatefulWidget {
  final int amountEgp;
  final String orderReference;
  final String customerName;
  final String email;
  final String phone;
  final String city;

  const PaymentScreen({
    super.key,
    required this.amountEgp,
    required this.orderReference,
    required this.customerName,
    required this.email,
    required this.phone,
    required this.city,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  final _formKey = GlobalKey<FormState>();
  final _holderController = TextEditingController();
  final _numberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvcController = TextEditingController();
  bool _processing = false;
  String? _error;

  @override
  void dispose() {
    _holderController.dispose();
    _numberController.dispose();
    _expiryController.dispose();
    _cvcController.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    setState(() => _error = null);

    if (PaymentService.isLiveConfigured) {
      setState(() => _processing = true);
      final result = await PaymentService.payLiveWithPaymob(
        amountEgp: widget.amountEgp,
        orderReference: widget.orderReference,
        customerName: widget.customerName,
        email: widget.email,
        phone: widget.phone,
        city: widget.city,
      );
      if (!mounted) return;
      setState(() => _processing = false);
      if (result.success) {
        Navigator.pop(context, result);
      } else {
        setState(() => _error = result.message);
      }
      return;
    }

    if (!_formKey.currentState!.validate()) return;
    final validation = PaymentService.validateTestCard(
      number: _numberController.text,
      expiry: _expiryController.text,
      cvc: _cvcController.text,
      holder: _holderController.text,
    );
    if (validation != null) {
      setState(() => _error = validation);
      return;
    }
    setState(() => _processing = true);
    final result = await PaymentService.payTestMode(
      cardNumber: _numberController.text,
      amountEgp: widget.amountEgp,
      orderReference: widget.orderReference,
    );
    if (!mounted) return;
    setState(() => _processing = false);
    if (result.success) {
      Navigator.pop(context, result);
    } else {
      setState(() => _error = result.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final live = PaymentService.isLiveConfigured;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FC),
        elevation: 0,
        leading: IconButton(
          onPressed: _processing ? null : () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: deepNavy),
        ),
        title: const Text(
          'Card Payment',
          style: TextStyle(fontWeight: FontWeight.bold, color: deepNavy),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color:
                      live
                          ? ecoGreen.withValues(alpha: 0.12)
                          : energyOrange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Icon(
                      live ? Icons.lock_outline : Icons.science_outlined,
                      color: live ? ecoGreen : energyOrange,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        live
                            ? 'Secure payment by Paymob. You will enter '
                                'your card on Paymob\'s page.'
                            : 'TEST MODE — demo gateway for the graduation '
                                'project. No real money will be charged. '
                                'Test card: 5123 4567 8901 2346, '
                                'expiry 01/39, CVC 123.',
                        style: const TextStyle(color: deepNavy, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: deepNavy,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Flexible(
                      child: Text(
                        'Amount to pay',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        formatPrice(widget.amountEgp),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (!live) ...[
                const SizedBox(height: 20),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _holderController,
                        textInputAction: TextInputAction.next,
                        decoration: _decoration(
                          'Card Holder Name',
                          'e.g. Nour Islam',
                          Icons.person_outline,
                        ),
                        validator:
                            (v) =>
                                (v == null || v.trim().length < 3)
                                    ? 'Enter the card holder name'
                                    : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _numberController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(19),
                          _CardNumberFormatter(),
                        ],
                        decoration: _decoration(
                          'Card Number',
                          '5123 4567 8901 2346',
                          Icons.credit_card_outlined,
                        ),
                        validator:
                            (v) =>
                                PaymentService.luhnValid(v ?? '')
                                    ? null
                                    : 'Enter a valid card number',
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _expiryController,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(4),
                                _ExpiryFormatter(),
                              ],
                              decoration: _decoration(
                                'Expiry',
                                '01/39',
                                Icons.calendar_month_outlined,
                              ),
                              validator:
                                  (v) =>
                                      RegExp(r'^\d{2}/\d{2}$').hasMatch(v ?? '')
                                          ? null
                                          : 'Use MM/YY',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _cvcController,
                              keyboardType: TextInputType.number,
                              obscureText: true,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(4),
                              ],
                              decoration: _decoration(
                                'CVC',
                                '123',
                                Icons.lock_outline,
                              ),
                              validator:
                                  (v) =>
                                      RegExp(r'^\d{3,4}$').hasMatch(v ?? '')
                                          ? null
                                          : 'Enter CVC',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _processing ? null : _pay,
                  icon:
                      _processing
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                          : const Icon(Icons.lock_outline),
                  label: Text(
                    live
                        ? 'Continue to Paymob • ${formatPrice(widget.amountEgp)}'
                        : 'Pay ${formatPrice(widget.amountEgp)} (Test)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: energyOrange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Card numbers are never stored by ReCart Mart.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String label, String hint, IconData icon) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: deepNavy),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: energyOrange, width: 1.5),
      ),
    );
  }
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll('/', '');
    final text =
        digits.length <= 2
            ? digits
            : '${digits.substring(0, 2)}/${digits.substring(2)}';
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
