import 'package:flutter/material.dart';

import 'app_shell.dart';
import 'cart_screen.dart';

import '../../core/currency.dart';
import '../../models/order.dart';
import '../../services/cart_service.dart';
import '../../services/listings_service.dart';
import '../../widgets/product_image.dart';

/// Full details of one order: items, totals, payment, delivery
/// address, estimated delivery and a status timeline.
/// Opened by tapping an order card in My Account.
class OrderDetailsScreen extends StatelessWidget {
  final Order order;

  const OrderDetailsScreen({super.key, required this.order});

  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  static const List<String> steps = [
    'Order Placed',
    'Processing',
    'Shipped',
    'Delivered',
  ];

  /// Index of the current timeline step for a stored order status.
  /// Payment Pending / Processing mean the order is being prepared
  /// (step 2); unknown statuses fall back to Processing too.
  static int currentStepFor(String status) {
    switch (status.trim().toLowerCase()) {
      case 'delivered':
        return 3;
      case 'shipped':
      case 'out for delivery':
        return 2;
      case 'placed':
      case 'order placed':
        return 0;
      default:
        // 'Processing', 'Payment Pending', anything else.
        return 1;
    }
  }

  bool get _isCancelled => order.status.trim().toLowerCase() == 'cancelled';

  DateTime get _estimatedDelivery => order.date.add(const Duration(days: 3));

  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  Future<void> _buyAgain(BuildContext context) async {
    var addedItems = 0;
    for (final item in order.items) {
      if (ListingsService.findById(item.productId) != null) {
        await CartService.add(item.productId, quantity: item.quantity);
        addedItems += item.quantity;
      }
    }
    if (!context.mounted) return;
    if (addedItems == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('These products are no longer available.'),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('$addedItems item(s) added to your cart'),
          action: SnackBarAction(
            label: 'View Cart',
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Order Details',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      order.id,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: deepNavy,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: (_isCancelled ? energyOrange : ecoGreen)
                          .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      order.status,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _isCancelled ? energyOrange : ecoGreen,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Ordered on ${_formatDate(order.date)} • '
                '${order.totalItems} item(s)',
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 16),
              _Card(
                title: 'Track Your Order',
                icon: Icons.local_shipping_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_isCancelled)
                      const Row(
                        children: [
                          Icon(Icons.cancel_outlined, color: energyOrange),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'This order was cancelled.',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: deepNavy,
                              ),
                            ),
                          ),
                        ],
                      )
                    else ...[
                      _StatusTimeline(
                        currentStep: currentStepFor(order.status),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(
                            Icons.event_outlined,
                            size: 18,
                            color: ecoGreen,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Estimated delivery: '
                              '${_formatDate(_estimatedDelivery)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: deepNavy,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _Card(
                title: 'Items',
                icon: Icons.shopping_bag_outlined,
                child: Column(
                  children: [
                    for (final item in order.items) ...[
                      Row(
                        children: [
                          _itemThumbnail(item),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: const TextStyle(color: deepNavy),
                                ),
                                Text(
                                  '${formatPrice(item.price)} x '
                                  '${item.quantity}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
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
                      const SizedBox(height: 10),
                    ],
                    const Divider(height: 8),
                    const SizedBox(height: 6),
                    _TotalRow(
                      label: 'Subtotal',
                      value: formatPrice(order.subtotal),
                    ),
                    if (order.discount > 0) ...[
                      const SizedBox(height: 6),
                      _TotalRow(
                        label:
                            order.couponCode == null
                                ? 'Discount'
                                : 'Discount (${order.couponCode})',
                        value: '- ${formatPrice(order.discount)}',
                        valueColor: ecoGreen,
                      ),
                    ],
                    const SizedBox(height: 6),
                    _TotalRow(
                      label: 'Delivery',
                      value:
                          order.deliveryFee == 0
                              ? 'Free'
                              : formatPrice(order.deliveryFee),
                      valueColor: order.deliveryFee == 0 ? ecoGreen : deepNavy,
                    ),
                    const SizedBox(height: 6),
                    _TotalRow(
                      label: 'Total',
                      value: formatPrice(order.total),
                      isBold: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _Card(
                title: 'Payment & Delivery',
                icon: Icons.payment_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TotalRow(label: 'Payment', value: order.paymentMethod),
                    const SizedBox(height: 6),
                    _TotalRow(
                      label: 'Payment Status',
                      value: order.paymentStatus,
                    ),
                    const Divider(height: 22),
                    Text(
                      order.customerName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: deepNavy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${order.address}, ${order.city}\n${order.phone}',
                      style: const TextStyle(
                        color: Colors.black54,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () => _buyAgain(context),
                  icon: const Icon(Icons.replay),
                  label: const Text(
                    'Buy Again',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _itemThumbnail(OrderItem item) {
    final product = ListingsService.findById(item.productId);
    if (product == null) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: energyOrange.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.shopping_bag_outlined, color: energyOrange),
      );
    }
    return ProductImage(
      product: product,
      width: 48,
      height: 48,
      borderRadius: 10,
      iconSize: 24,
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  final int currentStep;

  const _StatusTimeline({required this.currentStep});

  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < OrderDetailsScreen.steps.length; i++) _stepRow(i),
      ],
    );
  }

  Widget _stepRow(int index) {
    final isDone = index < currentStep;
    final isCurrent = index == currentStep;
    final isLast = index == OrderDetailsScreen.steps.length - 1;
    final circleColor =
        isDone
            ? ecoGreen
            : isCurrent
            ? energyOrange
            : Colors.grey.shade300;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: circleColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isDone
                      ? Icons.check
                      : isCurrent
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 16,
                  color: isDone || isCurrent ? Colors.white : Colors.grey,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isDone ? ecoGreen : Colors.grey.shade300,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Padding(
            padding: EdgeInsets.only(top: 4, bottom: isLast ? 0 : 18),
            child: Text(
              OrderDetailsScreen.steps[index],
              style: TextStyle(
                fontWeight:
                    isDone || isCurrent ? FontWeight.bold : FontWeight.normal,
                color: isDone || isCurrent ? deepNavy : Colors.black45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _Card({required this.title, required this.icon, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFFF57C00), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0B1F44),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final bool isBold;

  const _TotalRow({
    required this.label,
    required this.value,
    this.valueColor = const Color(0xFF0B1F44),
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: isBold ? 16 : 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: const Color(0xFF0B1F44),
            ),
          ),
        ),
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
