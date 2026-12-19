import 'package:flutter/material.dart';

import 'app_shell.dart';

import '../../core/currency.dart';

import '../../models/order.dart';
import '../../models/product.dart';
import '../../services/auth_service.dart';
import '../../services/favorites_service.dart';
import '../../services/listings_service.dart';
import '../../services/firebase_service.dart';
import '../../services/firestore_service.dart';
import '../../services/orders_service.dart';
import '../../widgets/role_selector.dart';
import 'addresses_screen.dart';
import 'cart_screen.dart';
import 'auth_screens.dart';
import 'help_screen.dart';
import 'order_details_screen.dart';
import 'settings_screen.dart';
import 'sell_screen.dart';
import 'wishlist_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  void _confirmLogout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Log out?'),
          content: const Text(
            'You will go back to the Customer / Seller choice screen. '
            'Your cart, wishlist and orders stay saved on this device.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                await AuthService.logout();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const WelcomeChoiceScreen(),
                  ),
                  (route) => false,
                );
              },
              child: const Text(
                'Log Out',
                style: TextStyle(color: energyOrange),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ordersKey = GlobalKey();
    final displayName = AuthService.displayName;
    final email = AuthService.currentUser ?? 'Not signed in';
    final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : 'G';

    return AppShell(
      title: 'My Account',
      currentIndex: 4,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [deepNavy, Color(0xFF14315E)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: energyOrange,
                      child: Text(
                        initial,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            email,
                            style: const TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              RoleBadge(role: AuthService.currentRole),
                              if (AuthService.isSeller)
                                Text(
                                  AuthService.storeName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Buy • Sell • Recycle',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.5,
                              color: ecoGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ValueListenableBuilder<List<Order>>(
                    valueListenable: OrdersService.orders,
                    builder: (context, orders, _) {
                      return _StatCard(
                        icon: Icons.receipt_long_outlined,
                        label: 'Orders',
                        value: '${orders.length}',
                        color: energyOrange,
                        onTap: () {
                          final target = ordersKey.currentContext;
                          if (target != null) {
                            Scrollable.ensureVisible(
                              target,
                              duration: const Duration(milliseconds: 450),
                            );
                          }
                        },
                      );
                    },
                  ),
                  ValueListenableBuilder<Set<String>>(
                    valueListenable: FavoritesService.favoriteIds,
                    builder: (context, favoriteIds, _) {
                      return _StatCard(
                        icon: Icons.favorite_border,
                        label: 'Wishlist',
                        value: '${favoriteIds.length}',
                        color: Colors.red,
                        onTap:
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const WishlistScreen(),
                              ),
                            ),
                      );
                    },
                  ),
                  ValueListenableBuilder<List<Product>>(
                    valueListenable: ListingsService.userProducts,
                    builder: (context, listings, _) {
                      return _StatCard(
                        icon: Icons.storefront_outlined,
                        label: 'My Listings',
                        value: '${listings.length}',
                        color: ecoGreen,
                        onTap:
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SellScreen(),
                              ),
                            ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _MenuTile(
                icon: Icons.shopping_cart_outlined,
                title: 'My Cart',
                subtitle: 'Review items before checkout',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CartScreen()),
                  );
                },
              ),
              _MenuTile(
                icon: Icons.favorite_border,
                title: 'My Wishlist',
                subtitle: 'Products you saved with the heart',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WishlistScreen()),
                  );
                },
              ),
              _MenuTile(
                icon:
                    AuthService.isSeller
                        ? Icons.storefront_outlined
                        : Icons.add_circle_outline,
                title:
                    AuthService.isSeller
                        ? 'My Store / Seller Dashboard'
                        : 'Become a Seller',
                subtitle:
                    AuthService.isSeller
                        ? 'Manage ${AuthService.storeName} and your listings'
                        : 'Open a store and sell your products',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SellScreen()),
                  );
                },
              ),
              if (AuthService.isSeller)
                _MenuTile(
                  icon: Icons.shopping_bag_outlined,
                  title: 'Switch to Customer',
                  subtitle: 'Shop as a customer (your store stays saved)',
                  onTap: () async {
                    await AuthService.switchRole(UserRole.customer);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'You are now shopping as a Customer. '
                            'Log in as Seller next time to open your store.',
                          ),
                        ),
                      );
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AccountScreen(),
                        ),
                        (route) => false,
                      );
                    }
                  },
                ),
              const SizedBox(height: 8),
              Text(
                'My Orders',
                key: ordersKey,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: deepNavy,
                ),
              ),
              const SizedBox(height: 10),
              ValueListenableBuilder<List<Order>>(
                valueListenable: OrdersService.orders,
                builder: (context, orders, _) {
                  if (orders.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 48,
                            color: energyOrange,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'No orders yet',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: deepNavy,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Your orders will appear here after checkout.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.black54),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: [
                      for (final order in orders) _OrderCard(order: order),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              _MenuTile(
                icon: Icons.location_on_outlined,
                title: 'My Addresses',
                subtitle: 'Saved delivery addresses for faster checkout',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddressesScreen()),
                  );
                },
              ),
              _MenuTile(
                icon: Icons.help_outline,
                title: 'Help & Support',
                subtitle: 'FAQs, delivery, payment and about ReCart Mart',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HelpScreen()),
                  );
                },
              ),
              _MenuTile(
                icon: Icons.settings_outlined,
                title: 'Settings',
                subtitle: 'Notifications and recently viewed history',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                },
              ),
              const SizedBox(height: 10),
              _BackendStatusCard(),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () => _confirmLogout(context),
                  icon: const Icon(Icons.logout),
                  label: const Text(
                    'Log Out',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: energyOrange,
                    side: const BorderSide(color: energyOrange),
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
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback? onTap;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 6),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0B1F44),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: energyOrange.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: energyOrange),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, color: deepNavy),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 17,
          color: deepNavy,
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;

  const _OrderCard({required this.order});

  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  String get _formattedDate {
    final date = order.date;
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => OrderDetailsScreen(order: order)),
        );
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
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
                Expanded(
                  child: Text(
                    order.id,
                    style: const TextStyle(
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
                    color: ecoGreen.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    order.status,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: ecoGreen,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '$_formattedDate • ${order.totalItems} item(s) • '
              '${order.paymentMethod}',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const Divider(height: 20),
            for (final item in order.items) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item.name} x${item.quantity}',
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
              const SizedBox(height: 6),
            ],
            const Divider(height: 16),
            if (order.discount > 0) ...[
              Row(
                children: [
                  Text(
                    order.couponCode == null
                        ? 'Discount'
                        : 'Discount (${order.couponCode})',
                    style: const TextStyle(color: deepNavy),
                  ),
                  const Spacer(),
                  Text(
                    '- ${formatPrice(order.discount)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: ecoGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],
            Row(
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: deepNavy,
                  ),
                ),
                const Spacer(),
                Text(
                  formatPrice(order.total),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: energyOrange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Payment: ${order.paymentStatus}',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 4),
            Text(
              'Deliver to: ${order.address}, ${order.city}',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 8),
            const Row(
              children: [
                Icon(
                  Icons.local_shipping_outlined,
                  size: 16,
                  color: energyOrange,
                ),
                SizedBox(width: 6),
                Text(
                  'Tap to track your order',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: energyOrange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows whether the app is online on Firebase/Firestore or in local
/// demo mode, and (online only) offers the one-tap catalogue seed.
class _BackendStatusCard extends StatefulWidget {
  @override
  State<_BackendStatusCard> createState() => _BackendStatusCardState();
}

class _BackendStatusCardState extends State<_BackendStatusCard> {
  bool _seeding = false;
  String? _message;

  Future<void> _seed() async {
    setState(() {
      _seeding = true;
      _message = null;
    });
    try {
      final count = await FirestoreService.seedCatalogue();
      await ListingsService.loadRemote();
      if (!mounted) return;
      setState(
        () =>
            _message =
                'Seeded/updated $count products with photos in Firestore.',
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _message = 'Seeding failed: $error');
    } finally {
      if (mounted) setState(() => _seeding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final online = FirebaseService.isAvailable;
    return Container(
      padding: const EdgeInsets.all(16),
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
              Icon(
                online ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
                color:
                    online ? const Color(0xFF22C55E) : const Color(0xFFF57C00),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  FirebaseService.modeLabel,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0B1F44),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            online
                ? 'Products, orders, wishlist and listings sync with Firestore.'
                : 'Firebase is not configured on this build yet, so data '
                    'stays on this device. See docs/FIREBASE_SETUP.md.',
            style: const TextStyle(color: Colors.black54),
          ),
          if (online) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _seeding ? null : _seed,
              icon:
                  _seeding
                      ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : const Icon(Icons.upload_outlined),
              label: const Text('Seed / update 347 products + photos'),
            ),
          ],
          if (_message != null) ...[
            const SizedBox(height: 8),
            Text(_message!, style: const TextStyle(color: Colors.black87)),
          ],
        ],
      ),
    );
  }
}
