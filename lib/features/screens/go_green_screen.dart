import 'package:flutter/material.dart';

import '../../core/currency.dart';
import '../../models/product.dart';
import '../../services/listings_service.dart';
import '../../widgets/product_image.dart';
import 'app_shell.dart';
import 'product_details_screen.dart';
import 'products_screen.dart';
import 'sell_screen.dart';

/// "Go Green" page: the eco corner of Recart mart.
///
/// Purpose, in plain words: instead of throwing things away, buy
/// Recycled products (made from recycled materials) and pre-loved
/// Used products, and sell your own used items so someone else can
/// use them. Less waste, lower prices, same planet.
///
/// The page explains that, shows live counts from the catalogue,
/// lets you browse Recycled products by category, shows real
/// Recycled products with photos, and ends with a "sell your used
/// item" call to action. No dead ends.
class GoGreenScreen extends StatelessWidget {
  const GoGreenScreen({super.key});

  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  static const List<(String, IconData)> _categories = [
    ('Electronics', Icons.laptop_mac),
    ('Fashion', Icons.checkroom),
    ('Home & Furniture', Icons.chair_outlined),
    ('Appliances', Icons.local_laundry_service_outlined),
    ('Mobiles', Icons.smartphone),
    ('Accessories', Icons.headphones),
    ('Sports', Icons.sports_basketball),
    ('Beauty & Care', Icons.spa_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Go Green',
      currentIndex: 1,
      body: ValueListenableBuilder<List<Product>>(
        valueListenable: ListingsService.userProducts,
        builder: (context, _, __) {
          return ValueListenableBuilder<List<Product>>(
            valueListenable: ListingsService.remoteProducts,
            builder: (context, __, ___) => _buildPage(context),
          );
        },
      ),
    );
  }

  Widget _buildPage(BuildContext context) {
    final all = ListingsService.allProducts;
    final recycled = all.where((p) => p.condition == 'Recycled').toList();
    final usedCount = all.where((p) => p.condition == 'Used').length;
    final shownRecycled = recycled.take(12).toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF14532D), ecoGreen],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.eco, size: 40, color: Colors.white),
                      SizedBox(width: 12),
                      Text(
                        'Go Green ♻️',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Shop recycled & pre-loved items instead of throwing '
                    'things away. You save money, and the planet gets '
                    'less waste.',
                    style: TextStyle(
                      fontSize: 15.5,
                      height: 1.45,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Recycled = made from recycled materials. '
                    'Used = pre-loved, given a second life.',
                    style: TextStyle(color: Colors.white70, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _CountCard(
                    key: const ValueKey('go-green-recycled-count'),
                    icon: Icons.recycling,
                    count: recycled.length,
                    label: 'Recycled products',
                    color: ecoGreen,
                    onTap: () => _openProducts(context, 'Recycled', 'All'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _CountCard(
                    key: const ValueKey('go-green-used-count'),
                    icon: Icons.autorenew,
                    count: usedCount,
                    label: 'Pre-loved (Used)',
                    color: energyOrange,
                    onTap: () => _openProducts(context, 'Used', 'All'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const Text(
              'Browse Recycled by Category',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: deepNavy,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pick a category to see only its recycled products.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final (name, icon) in _categories)
                  _CategoryChip(
                    name: name,
                    icon: icon,
                    count: recycled.where((p) => p.category == name).length,
                    onTap: () => _openProducts(context, 'Recycled', name),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Recycled Products',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: deepNavy,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _openProducts(context, 'Recycled', 'All'),
                  child: const Text(
                    'See all',
                    style: TextStyle(
                      color: ecoGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (shownRecycled.isEmpty)
              const Text(
                'No recycled products yet. Be the first to sell one!',
                style: TextStyle(color: Colors.black54),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: shownRecycled.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 254,
                ),
                itemBuilder:
                    (context, index) =>
                        _RecycledCard(product: shownRecycled[index]),
              ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFE7F8EE),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.volunteer_activism, color: ecoGreen),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Have something you no longer use?',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: deepNavy,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Sell your used item on Recart mart instead of '
                    'throwing it away. Someone else gets a good deal, '
                    'you earn money, and nothing goes to waste.',
                    style: TextStyle(color: Colors.black54, height: 1.4),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SellScreen(),
                            ),
                          ),
                      icon: const Icon(Icons.storefront),
                      label: const Text(
                        'Sell Your Used Item',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ecoGreen,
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
            const SizedBox(height: 22),
            const Text(
              'Small Eco Tips',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: deepNavy,
              ),
            ),
            const SizedBox(height: 12),
            const _TipCard(
              icon: Icons.recycling,
              title: 'Choose recycled materials',
              text:
                  'Recycled products reuse materials that would '
                  'otherwise end up as waste.',
            ),
            const _TipCard(
              icon: Icons.autorenew,
              title: 'Buy pre-loved, save money',
              text:
                  'A used item in good condition costs much less '
                  'than new and works just as well.',
            ),
            const _TipCard(
              icon: Icons.build_circle_outlined,
              title: 'Refurbished = renewed',
              text:
                  'Refurbished products are inspected and repaired, '
                  'so they feel new without the new price.',
            ),
          ],
        ),
      ),
    );
  }

  void _openProducts(BuildContext context, String condition, String category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => ProductsScreen(condition: condition, category: category),
      ),
    );
  }
}

class _CountCard extends StatelessWidget {
  const _CountCard({
    super.key,
    required this.icon,
    required this.count,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final int count;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 30, color: color),
            const SizedBox(height: 10),
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: GoGreenScreen.deepNavy,
              ),
            ),
            Text(label, style: const TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.name,
    required this.icon,
    required this.count,
    required this.onTap,
  });

  final String name;
  final IconData icon;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: GoGreenScreen.ecoGreen.withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: GoGreenScreen.ecoGreen),
            const SizedBox(width: 8),
            Text(
              '$name ($count)',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: GoGreenScreen.deepNavy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecycledCard extends StatelessWidget {
  const _RecycledCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap:
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductDetailsScreen(product: product),
            ),
          ),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ProductImage(
                  product: product,
                  height: 118,
                  width: double.infinity,
                  borderRadius: 18,
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: GoGreenScreen.ecoGreen,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Recycled',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: GoGreenScreen.deepNavy,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.category,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatPrice(product.price),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: GoGreenScreen.ecoGreen,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: GoGreenScreen.ecoGreen.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: GoGreenScreen.ecoGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: GoGreenScreen.deepNavy,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  text,
                  style: const TextStyle(color: Colors.black54, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
