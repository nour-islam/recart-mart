import 'package:flutter/material.dart';

import 'app_shell.dart';

import '../../widgets/product_image.dart';
import '../../core/currency.dart';

import '../../models/product.dart';
import '../../services/cart_service.dart';
import '../../services/favorites_service.dart';
import '../../services/listings_service.dart';
import 'product_details_screen.dart';

class ProductsScreen extends StatefulWidget {
  final String condition;
  final String category;

  const ProductsScreen({
    super.key,
    required this.condition,
    required this.category,
  });

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  final List<String> conditions = const [
    'All',
    'New',
    'Used',
    'Refurbished',
    'Recycled',
  ];

  late String selectedCondition;
  String _sort = 'Featured';
  String _priceRange = 'All Prices';

  static const List<String> priceRanges = [
    'All Prices',
    'Under 1,000',
    '1,000–5,000',
    '5,000–20,000',
    'Over 20,000',
  ];

  bool _matchesPrice(int price) {
    switch (_priceRange) {
      case 'Under 1,000':
        return price < 1000;
      case '1,000–5,000':
        return price >= 1000 && price <= 5000;
      case '5,000–20,000':
        return price > 5000 && price <= 20000;
      case 'Over 20,000':
        return price > 20000;
      default:
        return true;
    }
  }

  @override
  void initState() {
    super.initState();
    selectedCondition = widget.condition;
  }

  List<Product> get filteredProducts {
    final products =
        ListingsService.allProducts.where((product) {
          final matchesCategory =
              widget.category == 'All' || product.category == widget.category;
          final matchesCondition =
              selectedCondition == 'All' ||
              product.condition == selectedCondition;

          return matchesCategory &&
              matchesCondition &&
              _matchesPrice(product.price);
        }).toList();
    switch (_sort) {
      case 'Price: Low to High':
        products.sort((a, b) => a.price.compareTo(b.price));
      case 'Price: High to Low':
        products.sort((a, b) => b.price.compareTo(a.price));
      case 'Top Rated':
        products.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return products;
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild when listings / remote catalogue change under this page.
    return ValueListenableBuilder<List<Product>>(
      valueListenable: ListingsService.userProducts,
      builder: (context, _, __) {
        return ValueListenableBuilder<List<Product>>(
          valueListenable: ListingsService.remoteProducts,
          builder: (context, __, ___) => _buildPage(context),
        );
      },
    );
  }

  Widget _buildPage(BuildContext context) {
    final products = filteredProducts;

    return AppShell(
      title: widget.category,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text(
                  widget.category == 'All'
                      ? '$selectedCondition products (all categories)'
                      : selectedCondition == 'All'
                      ? 'All ${widget.category} products'
                      : '$selectedCondition ${widget.category} products',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: deepNavy,
                  ),
                ),
              ),
              SizedBox(
                height: 52,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: conditions.length,
                  itemBuilder: (context, index) {
                    final condition = conditions[index];
                    final isSelected = selectedCondition == condition;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(condition),
                        selected: isSelected,
                        selectedColor: energyOrange,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : deepNavy,
                          fontWeight: FontWeight.bold,
                        ),
                        onSelected: (_) {
                          setState(() => selectedCondition = condition);
                        },
                      ),
                    );
                  },
                ),
              ),
              SizedBox(
                height: 52,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: priceRanges.length,
                  itemBuilder: (context, index) {
                    final range = priceRanges[index];
                    final isSelected = _priceRange == range;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          range == 'All Prices' ? range : 'EGP $range',
                        ),
                        selected: isSelected,
                        selectedColor: ecoGreen,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : deepNavy,
                          fontWeight: FontWeight.bold,
                        ),
                        onSelected: (_) {
                          setState(() => _priceRange = range);
                        },
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                child: Row(
                  children: [
                    const Text(
                      'Sort:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: deepNavy,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButton<String>(
                        value: _sort,
                        isExpanded: true,
                        underline: const SizedBox.shrink(),
                        items:
                            const [
                                  'Featured',
                                  'Price: Low to High',
                                  'Price: High to Low',
                                  'Top Rated',
                                ]
                                .map(
                                  (value) => DropdownMenuItem(
                                    value: value,
                                    child: Text(value),
                                  ),
                                )
                                .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _sort = value);
                          }
                        },
                      ),
                    ),
                    Text('${products.length} items'),
                  ],
                ),
              ),
              Expanded(
                child:
                    products.isEmpty
                        ? Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.search_off,
                                  size: 72,
                                  color: ecoGreen,
                                ),
                                SizedBox(height: 16),
                                const Text(
                                  'No products found',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: deepNavy,
                                  ),
                                ),
                                SizedBox(height: 8),
                                const Text(
                                  'Try another condition or price range.',
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed:
                                      () => setState(() {
                                        selectedCondition = 'All';
                                        _priceRange = 'All Prices';
                                      }),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: energyOrange,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Reset Filters'),
                                ),
                              ],
                            ),
                          ),
                        )
                        : GridView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: products.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                mainAxisExtent: 344,
                              ),
                          itemBuilder: (context, index) {
                            return _ProductCard(product: products[index]);
                          },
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

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailsScreen(product: product),
          ),
        );
      },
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
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      formatPrice(product.price),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B1F44),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    CartService.add(product.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${product.name} added to cart')),
                    );
                  },
                  icon: const Icon(
                    Icons.add_shopping_cart,
                    size: 22,
                    color: Color(0xFFF57C00),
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
