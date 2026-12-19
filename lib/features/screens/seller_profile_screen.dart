import 'package:flutter/material.dart';

import 'app_shell.dart';

import '../../widgets/product_image.dart';
import '../../widgets/product_reviews.dart';
import '../../core/currency.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../models/review.dart';
import '../../services/listings_service.dart';
import '../../services/reviews_service.dart';
import 'categories_screen.dart';
import 'product_details_screen.dart';

class SellerProfileScreen extends StatefulWidget {
  final String sellerName;

  const SellerProfileScreen({super.key, required this.sellerName});

  @override
  State<SellerProfileScreen> createState() => _SellerProfileScreenState();
}

class _SellerProfileScreenState extends State<SellerProfileScreen> {
  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  bool isFollowing = false;
  List<(ProductReview, String)> _sellerReviews = const [];

  @override
  void initState() {
    super.initState();
    _loadFollowing();
    _loadReviews();
  }

  Future<void> _loadFollowing() async {
    final prefs = await SharedPreferences.getInstance();
    final followed = prefs.getStringList('followed_sellers') ?? <String>[];
    final remote = await FirestoreService.fetchFollowing();
    if (!mounted) return;
    setState(
      () =>
          isFollowing =
              followed.contains(widget.sellerName) ||
              remote.contains(widget.sellerName),
    );
  }

  Future<void> _loadReviews() async {
    final products =
        ListingsService.allProducts
            .where((product) => product.sellerName == widget.sellerName)
            .take(8)
            .toList();
    final collected = <(ProductReview, String)>[];
    for (final product in products) {
      final real = await ReviewsService.load(product.id);
      for (final review in ReviewsService.displayReviews(
        product,
        real,
      ).take(2)) {
        collected.add((review, product.name));
      }
    }
    collected.sort((a, b) => b.$1.createdAt.compareTo(a.$1.createdAt));
    if (!mounted) return;
    setState(() => _sellerReviews = collected.take(5).toList());
  }

  Future<void> _toggleFollow() async {
    setState(() => isFollowing = !isFollowing);
    final prefs = await SharedPreferences.getInstance();
    final followed =
        (prefs.getStringList('followed_sellers') ?? <String>[]).toSet();
    if (isFollowing) {
      followed.add(widget.sellerName);
    } else {
      followed.remove(widget.sellerName);
    }
    await prefs.setStringList('followed_sellers', followed.toList());
    await FirestoreService.setFollowing(widget.sellerName, isFollowing);
  }

  @override
  Widget build(BuildContext context) {
    final sellerProducts =
        ListingsService.allProducts
            .where((product) => product.sellerName == widget.sellerName)
            .toList();

    final seller = sellerProducts.isNotEmpty ? sellerProducts.first : null;
    final sellerRating = seller?.sellerRating ?? 0;
    final sellerSales = seller?.sellerSales ?? 0;

    return AppShell(
      title: 'Seller Profile',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: deepNavy,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 42,
                      backgroundColor: energyOrange,
                      child: Text(
                        widget.sellerName.isEmpty ? 'S' : widget.sellerName[0],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      widget.sellerName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '★ ${sellerRating.toStringAsFixed(1)} rating • $sellerSales sales',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _SellerStat(
                          value: '${sellerProducts.length}',
                          label: 'Listings',
                        ),
                        _SellerStat(value: '$sellerSales', label: 'Sales'),
                        _SellerStat(
                          value: sellerRating.toStringAsFixed(1),
                          label: 'Rating',
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (widget.sellerName != AuthService.displayName)
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _toggleFollow,
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                isFollowing ? ecoGreen : energyOrange,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            isFollowing ? 'Following' : 'Follow Seller',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Seller Products',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: deepNavy,
                ),
              ),
              const SizedBox(height: 12),
              if (sellerProducts.isEmpty) ...[
                const Text('No products available from this seller yet.'),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed:
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CategoriesScreen(),
                        ),
                      ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: energyOrange,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Browse Categories'),
                ),
              ] else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: sellerProducts.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 302,
                  ),
                  itemBuilder: (context, index) {
                    final product = sellerProducts[index];

                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => ProductDetailsScreen(product: product),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ProductImage(
                              product: product,
                              height: 96,
                              width: double.infinity,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              product.condition,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: product.color,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              product.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: deepNavy,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              formatPrice(product.price),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: deepNavy,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              if (_sellerReviews.isNotEmpty) ...[
                const SizedBox(height: 24),
                const Text(
                  'Recent Reviews',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: deepNavy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '★ ${sellerRating.toStringAsFixed(1)} seller rating • '
                  'latest reviews on this seller\'s products',
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 12),
                for (final (review, productName) in _sellerReviews) ...[
                  ReviewTile(review: review, productName: productName),
                  const SizedBox(height: 10),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SellerStat extends StatelessWidget {
  final String value;
  final String label;

  const _SellerStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white70)),
      ],
    );
  }
}
