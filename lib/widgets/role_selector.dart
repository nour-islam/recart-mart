import 'package:flutter/material.dart';

import '../services/auth_service.dart';

/// Customer / Seller picker used on Login and Register so the two
/// account types are visibly different before entering the app.
class RoleSelector extends StatelessWidget {
  const RoleSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final UserRole selected;
  final ValueChanged<UserRole> onChanged;

  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _RoleCard(
            key: const ValueKey('role-customer'),
            icon: Icons.shopping_bag_outlined,
            title: 'Customer',
            subtitle: 'Shop new, used &\nrecycled products',
            color: deepNavy,
            selected: selected == UserRole.customer,
            onTap: () => onChanged(UserRole.customer),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _RoleCard(
            key: const ValueKey('role-seller'),
            icon: Icons.storefront_outlined,
            title: 'Seller',
            subtitle: 'Open your store &\nsell your products',
            color: ecoGreen,
            selected: selected == UserRole.seller,
            onTap: () => onChanged(UserRole.seller),
          ),
        ),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.10) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? color : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(selected ? Icons.check_circle : icon, color: color, size: 30),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: selected ? color : const Color(0xFF0B1F44),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small Customer/Seller badge shown in Account and Seller Dashboard.
class RoleBadge extends StatelessWidget {
  const RoleBadge({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final seller = role == UserRole.seller;
    final color = seller ? const Color(0xFF22C55E) : const Color(0xFFF57C00);
    return Container(
      key: ValueKey('role-badge-${role.value}'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            seller ? Icons.storefront : Icons.shopping_bag,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 5),
          Text(
            role.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Ask for a store name, then upgrade the signed-in customer to a
/// seller. Returns true when the role was switched.
Future<bool> showBecomeSellerDialog(BuildContext context) async {
  final controller = TextEditingController(text: AuthService.storeName);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Become a Seller'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Open your store on Recart Mart and list new, used, '
              'refurbished or recycled products.',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Store name',
                hintText: 'e.g. Nour Store',
                prefixIcon: Icon(Icons.storefront_outlined),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF22C55E),
              foregroundColor: Colors.white,
            ),
            child: const Text('Open My Store'),
          ),
        ],
      );
    },
  );
  if (confirmed != true) return false;
  await AuthService.switchRole(
    UserRole.seller,
    storeName: controller.text.trim(),
  );
  return true;
}
