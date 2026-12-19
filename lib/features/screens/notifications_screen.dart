import 'package:flutter/material.dart';

import 'app_shell.dart';

import '../../core/currency.dart';
import '../../models/order.dart';
import '../../models/product.dart';
import '../../services/listings_service.dart';
import '../../services/orders_service.dart';
import '../../services/settings_service.dart';
import 'account_screen.dart';
import 'categories_screen.dart';
import 'product_details_screen.dart';
import 'settings_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Notifications',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ValueListenableBuilder<bool>(
            valueListenable: SettingsService.notificationsEnabled,
            builder: (context, notificationsEnabled, _) {
              if (!notificationsEnabled) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.notifications_off_outlined,
                        size: 72,
                        color: energyOrange,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Notifications are off',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: deepNavy,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Turn notifications on in Settings to see '
                        'order and listing updates here.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed:
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SettingsScreen(),
                              ),
                            ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: energyOrange,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Open Settings'),
                      ),
                    ],
                  ),
                );
              }
              return ValueListenableBuilder<List<Order>>(
                valueListenable: OrdersService.orders,
                builder: (context, orders, _) {
                  return ValueListenableBuilder<List<Product>>(
                    valueListenable: ListingsService.userProducts,
                    builder: (context, listings, _) {
                      return ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        children: [
                          for (final order in orders)
                            _NotificationTile(
                              icon: Icons.receipt_long_outlined,
                              color: energyOrange,
                              title: 'Order ${order.status}',
                              message:
                                  'Your order ${order.id} '
                                  '(${formatPrice(order.total)}) is '
                                  '${order.status.toLowerCase()} and will be '
                                  'delivered to ${order.city}.',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const AccountScreen(),
                                  ),
                                );
                              },
                            ),
                          for (final listing in listings)
                            _NotificationTile(
                              icon: Icons.storefront_outlined,
                              color: ecoGreen,
                              title: 'Your listing is live',
                              message:
                                  '"${listing.name}" '
                                  '(${listing.condition} • ${listing.category}) '
                                  'is now visible to buyers for '
                                  '${formatPrice(listing.price)}.',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (_) => ProductDetailsScreen(
                                          product: listing,
                                        ),
                                  ),
                                );
                              },
                            ),
                          _NotificationTile(
                            onTap:
                                () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (_) => const CategoriesScreen(
                                          initialCondition: 'Recycled',
                                        ),
                                  ),
                                ),
                            icon: Icons.eco_outlined,
                            color: ecoGreen,
                            title: 'Choose smart, save the planet',
                            message:
                                'Buying used, refurbished or recycled products '
                                'saves money and reduces waste. '
                                'Buy • Sell • Recycle',
                          ),
                          _NotificationTile(
                            onTap:
                                () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const CategoriesScreen(),
                                  ),
                                ),
                            icon: Icons.local_shipping_outlined,
                            color: deepNavy,
                            title: 'Free delivery',
                            message:
                                'Orders of EGP 5,000 or more are delivered '
                                'for free anywhere in Egypt.',
                          ),
                          _NotificationTile(
                            onTap:
                                () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (_) => const CategoriesScreen(
                                          initialCondition: 'Refurbished',
                                        ),
                                  ),
                                ),
                            icon: Icons.verified_outlined,
                            color: deepNavy,
                            title: 'Recart Certified',
                            message:
                                'Refurbished products marked Recart Certified '
                                'are tested by our team and covered by warranty.',
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String message;
  final VoidCallback? onTap;

  const _NotificationTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.message,
    this.onTap,
  });

  static const Color deepNavy = Color(0xFF0B1F44);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(14),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, color: deepNavy),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(message, style: const TextStyle(height: 1.4)),
        ),
      ),
    );
  }
}
