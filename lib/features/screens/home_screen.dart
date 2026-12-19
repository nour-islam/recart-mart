import 'package:flutter/material.dart';

import 'app_shell.dart';

import '../../widgets/product_image.dart';
import '../../core/currency.dart';

import '../../models/product.dart';
import 'cart_screen.dart';
import 'categories_screen.dart';
import 'products_screen.dart';
import 'search_screen.dart';
import '../../services/cart_service.dart';
import '../../services/favorites_service.dart';
import '../../services/auth_service.dart';
import '../../services/listings_service.dart';
import '../../services/recently_viewed_service.dart';
import 'product_details_screen.dart';
import 'sell_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  /// Trending: the user's own listings first, then a curated mix with
  /// the best-rated product of each condition, so the section always
  /// shows the condition idea at a glance.
  @override
  void initState() {
    super.initState();
    // Firestore is the real catalogue source when online; retry here
    // in case the startup fetch raced sign-in or a flaky network.
    ListingsService.loadRemote();
  }

  List<Product> get products {
    final all = ListingsService.allProducts;
    final featured = <Product>[...ListingsService.userProducts.value.take(2)];
    for (final condition in ['New', 'Used', 'Refurbished', 'Recycled']) {
      final best =
          all.where((p) => p.condition == condition).toList()
            ..sort((a, b) => b.rating.compareTo(a.rating));
      for (final product in best) {
        if (featured.length >= 6) break;
        if (!featured.contains(product)) featured.add(product);
        break;
      }
    }
    for (final product in all) {
      if (featured.length >= 6) break;
      if (!featured.contains(product)) featured.add(product);
    }
    return featured.take(6).toList();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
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

  void _openCategories({String condition = 'All'}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoriesScreen(initialCondition: condition),
      ),
    );
  }

  void _openProduct(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailsScreen(product: product)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentIndex: 0,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            children: [
              TextField(
                readOnly: true,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SearchScreen()),
                  );
                },
                decoration: InputDecoration(
                  hintText: 'Search for products...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (AuthService.isSeller) ...[
                InkWell(
                  key: const ValueKey('home-seller-badge'),
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SellScreen()),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7F8EE),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: ecoGreen.withValues(alpha: .45),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.storefront_outlined,
                          color: ecoGreen,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Seller • ${AuthService.storeName}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: deepNavy,
                            ),
                          ),
                        ),
                        const Text(
                          'Open Dashboard',
                          style: TextStyle(
                            color: ecoGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: ecoGreen),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFF1E2), Color(0xFFE7F8EE)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Buy New. Buy Used.\nChoose Smart.',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              height: 1.2,
                              color: deepNavy,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'A smarter marketplace for everyone.',
                            style: TextStyle(color: Colors.black54),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () => _openCategories(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: energyOrange,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: const Text('Start Shopping →'),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.headphones, size: 76, color: deepNavy),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _ConditionCard(
                    icon: Icons.shopping_bag_outlined,
                    label: 'New\nProducts',
                    color: deepNavy,
                    onTap: () => _openCategories(condition: 'New'),
                  ),
                  _ConditionCard(
                    icon: Icons.autorenew,
                    label: 'Used\nProducts',
                    color: energyOrange,
                    onTap: () => _openCategories(condition: 'Used'),
                  ),
                  _ConditionCard(
                    icon: Icons.recycling,
                    label: 'Refurbished\nProducts',
                    color: ecoGreen,
                    onTap: () => _openCategories(condition: 'Refurbished'),
                  ),
                  _ConditionCard(
                    icon: Icons.eco_outlined,
                    label: 'Recycled\nGoods',
                    color: ecoGreen,
                    onTap: () => _openCategories(condition: 'Recycled'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Flexible(
                    child: Text(
                      'Trending Products',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: deepNavy,
                      ),
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed:
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => const ProductsScreen(
                                  condition: 'All',
                                  category: 'All',
                                ),
                          ),
                        ),
                    child: const Text('See All →'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              AnimatedBuilder(
                animation: Listenable.merge([
                  ListingsService.userProducts,
                  ListingsService.remoteProducts,
                ]),
                builder: (context, _) {
                  final trending = products;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: trending.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 368,
                        ),
                    itemBuilder: (context, index) {
                      final product = trending[index];

                      return _ProductCard(
                        product: product,
                        onTap: () => _openProduct(product),
                        onAddToCart: () {
                          CartService.add(product.id);
                          _showMessage('${product.name} added to cart');
                        },
                      );
                    },
                  );
                },
              ),
              ValueListenableBuilder<List<String>>(
                valueListenable: RecentlyViewedService.productIds,
                builder: (context, ids, _) {
                  final viewed = RecentlyViewedService.products;
                  if (viewed.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 18),
                      const Text(
                        'Recently Viewed',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: deepNavy,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 352,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: viewed.length,
                          itemBuilder: (context, index) {
                            final product = viewed[index];
                            return SizedBox(
                              width: 190,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: _ProductCard(
                                  product: product,
                                  onTap: () => _openProduct(product),
                                  onAddToCart: () {
                                    CartService.add(product.id);
                                    _showMessage(
                                      '${product.name} added to cart',
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConditionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ConditionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 27),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    height: 1.25,
                    color: Color(0xFF0B1F44),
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

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;

  const _ProductCard({
    required this.product,
    required this.onTap,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(10),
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
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: product.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      product.condition,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: product.color,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                ValueListenableBuilder<Set<String>>(
                  valueListenable: FavoritesService.favoriteIds,
                  builder: (context, favoriteIds, _) {
                    final isFavorite = favoriteIds.contains(product.id);

                    return IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => FavoritesService.toggle(product.id),
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        size: 22,
                        color:
                            isFavorite ? Colors.red : const Color(0xFF0B1F44),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            ProductImage(product: product, height: 96, width: double.infinity),
            const SizedBox(height: 8),
            Text(
              product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                height: 1.2,
                color: Color(0xFF0B1F44),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.star, size: 16, color: Color(0xFFF57C00)),
                const SizedBox(width: 4),
                Text(product.rating.toStringAsFixed(1)),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  formatPrice(product.price),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0B1F44),
                  ),
                ),
                Text(
                  formatPrice(product.oldPrice),
                  style: const TextStyle(
                    color: Colors.grey,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 38,
              child: ElevatedButton.icon(
                onPressed: onAddToCart,
                icon: const Icon(Icons.shopping_cart, size: 17),
                label: const Text(
                  'Add to Cart',
                  style: TextStyle(fontSize: 13),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0B1F44),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
