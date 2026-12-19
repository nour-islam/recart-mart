import 'package:flutter/material.dart';

import '../../core/currency.dart';
import 'package:flutter/services.dart';

import '../../models/order.dart';
import '../../services/cart_service.dart';
import '../../services/auth_service.dart';
import '../../services/orders_service.dart';
import '../../services/payment_service.dart';
import 'account_screen.dart';
import 'payment_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();

  String _paymentMethod = 'Cash on Delivery';

  @override
  void initState() {
    super.initState();
    if (AuthService.displayName != 'Guest') {
      _nameController.text = AuthService.displayName;
    }
    final lastOrder =
        OrdersService.orders.value.isEmpty
            ? null
            : OrdersService.orders.value.first;
    if (lastOrder != null) {
      _nameController.text = lastOrder.customerName;
      _phoneController.text = lastOrder.phone;
      _addressController.text = lastOrder.address;
      _cityController.text = lastOrder.city;
    }
  }

  bool _isPlacingOrder = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    if (CartService.cartItems.isEmpty) return;

    // Card: run the gateway first. In Test Mode this is the in-app
    // demo card form; live, it opens Paymob Unified Checkout.
    PaymentResult? payment;
    if (_paymentMethod == 'Card') {
      payment = await Navigator.push<PaymentResult>(
        context,
        MaterialPageRoute(
          builder:
              (_) => PaymentScreen(
                amountEgp: CartService.total,
                orderReference: 'RM-${DateTime.now().millisecondsSinceEpoch}',
                customerName: _nameController.text.trim(),
                email: AuthService.currentUser ?? 'customer@recartmart.app',
                phone: _phoneController.text.trim(),
                city: _cityController.text.trim(),
              ),
        ),
      );
      if (!mounted) return;
      if (payment == null || !payment.success) {
        // Cancelled or declined: keep the cart so she can retry.
        if (payment != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(payment.message)));
        }
        return;
      }
    }

    setState(() => _isPlacingOrder = true);
    try {
      final order = await OrdersService.placeOrder(
        paymentMethod:
            _paymentMethod == 'Card'
                ? PaymentService.modeLabel
                : _paymentMethod,
        customerName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        paymentStatus:
            _paymentMethod == 'Card' ? payment!.status : 'Pay on Delivery',
        paymentReference: payment?.reference,
        status: (payment?.pending ?? false) ? 'Payment Pending' : 'Processing',
      );
      await CartService.clear();
      if (!mounted) return;
      setState(() => _isPlacingOrder = false);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => _OrderConfirmationScreen(order: order),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isPlacingOrder = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not place the order. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FC),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: deepNavy),
        ),
        title: const Text(
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.bold, color: deepNavy),
        ),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<Map<String, int>>(
        valueListenable: CartService.items,
        builder: (context, items, _) {
          final cartItems = CartService.cartItems;

          if (cartItems.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.shopping_cart_outlined,
                      size: 80,
                      color: energyOrange,
                    ),
                    SizedBox(height: 16),
                    const Text(
                      'Your cart is empty',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: deepNavy,
                      ),
                    ),
                    SizedBox(height: 8),
                    const Text('Add products to your cart before checkout.'),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: energyOrange,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Continue Shopping'),
                    ),
                  ],
                ),
              ),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    _SectionTitle(
                      icon: Icons.receipt_long_outlined,
                      title: 'Order Summary',
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: _cardDecoration(),
                      child: Column(
                        children: [
                          for (final item in cartItems) ...[
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item.product.name} x${item.quantity}',
                                    style: const TextStyle(color: deepNavy),
                                  ),
                                ),
                                Text(
                                  formatPrice(item.total),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: deepNavy,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                          ],
                          const Divider(height: 16),
                          _SummaryRow(
                            label: 'Subtotal',
                            value: formatPrice(CartService.subtotal),
                          ),
                          const SizedBox(height: 6),
                          _SummaryRow(
                            label: 'Delivery',
                            value:
                                CartService.deliveryFee == 0
                                    ? 'Free'
                                    : formatPrice(CartService.deliveryFee),
                            valueColor:
                                CartService.deliveryFee == 0
                                    ? ecoGreen
                                    : deepNavy,
                          ),
                          const SizedBox(height: 6),
                          _SummaryRow(
                            label: 'Total',
                            value: formatPrice(CartService.total),
                            isBold: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    _SectionTitle(
                      icon: Icons.local_shipping_outlined,
                      title: 'Delivery Details',
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(
                        label: 'Full Name',
                        hint: 'Enter your full name',
                        icon: Icons.person_outline,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().length < 3) {
                          return 'Please enter your full name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
                      ],
                      decoration: _inputDecoration(
                        label: 'Phone Number',
                        hint: '01xxxxxxxxx',
                        icon: Icons.phone_outlined,
                      ),
                      validator: (value) {
                        final digits = (value ?? '').replaceAll(
                          RegExp(r'\D'),
                          '',
                        );
                        final normalized =
                            digits.startsWith('20') && digits.length == 12
                                ? '0${digits.substring(2)}'
                                : digits;
                        if (!RegExp(r'^01[0125]\d{8}$').hasMatch(normalized)) {
                          return 'Enter an Egyptian mobile number (01xxxxxxxxx)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _addressController,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(
                        label: 'Address',
                        hint: 'Street, building, apartment',
                        icon: Icons.home_outlined,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().length < 5) {
                          return 'Please enter your address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _cityController,
                      textInputAction: TextInputAction.done,
                      decoration: _inputDecoration(
                        label: 'City',
                        hint: 'Enter your city',
                        icon: Icons.location_city_outlined,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your city';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 22),
                    _SectionTitle(
                      icon: Icons.payment_outlined,
                      title: 'Payment Method',
                    ),
                    const SizedBox(height: 10),
                    _PaymentOption(
                      icon: Icons.payments_outlined,
                      title: 'Cash on Delivery',
                      subtitle: 'Pay when your order arrives',
                      isSelected: _paymentMethod == 'Cash on Delivery',
                      onTap:
                          () => setState(
                            () => _paymentMethod = 'Cash on Delivery',
                          ),
                    ),
                    const SizedBox(height: 10),
                    _PaymentOption(
                      icon: Icons.credit_card_outlined,
                      title: 'Card (Paymob)',
                      subtitle:
                          PaymentService.isLiveConfigured
                              ? 'Secure checkout by Paymob'
                              : 'Test Mode demo gateway — no real charge',
                      isSelected: _paymentMethod == 'Card',
                      onTap: () => setState(() => _paymentMethod = 'Card'),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isPlacingOrder ? null : _placeOrder,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: energyOrange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child:
                            _isPlacingOrder
                                ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                                : Text(
                                  'Place Order • ${formatPrice(CartService.total)}',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Colors.grey.shade200),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: deepNavy),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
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

class _OrderConfirmationScreen extends StatelessWidget {
  final Order order;

  const _OrderConfirmationScreen({required this.order});

  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: ecoGreen.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      size: 60,
                      color: ecoGreen,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Order Placed Successfully!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: deepNavy,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Thank you, ${order.customerName}. Your order '
                    '${order.id} is now ${order.status.toLowerCase()} '
                    'and will be delivered to ${order.city}.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(height: 1.5, color: Colors.black54),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      children: [
                        _SummaryRow(
                          label: 'Items',
                          value: '${order.totalItems}',
                        ),
                        const SizedBox(height: 6),
                        _SummaryRow(
                          label: 'Payment',
                          value: order.paymentMethod,
                        ),
                        const SizedBox(height: 6),
                        _SummaryRow(
                          label: 'Payment Status',
                          value: order.paymentStatus,
                        ),
                        const SizedBox(height: 6),
                        _SummaryRow(
                          label: 'Total',
                          value: formatPrice(order.total),
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: energyOrange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Continue Shopping',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AccountScreen(),
                          ),
                        );
                      },
                      child: const Text('View My Orders'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFF57C00)),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0B1F44),
          ),
        ),
      ],
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color:
              isSelected ? energyOrange.withValues(alpha: 0.10) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? energyOrange : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 28, color: deepNavy),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: deepNavy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected ? energyOrange : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final bool isBold;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor = const Color(0xFF0B1F44),
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: const Color(0xFF0B1F44),
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 18 : 14,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
