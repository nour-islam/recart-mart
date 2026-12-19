import 'package:flutter/material.dart';

import '../../core/currency.dart';
import 'package:flutter/services.dart';

import '../../models/product.dart';
import '../../services/auth_service.dart';
import '../../services/listings_service.dart';
import 'product_details_screen.dart';

class SellScreen extends StatefulWidget {
  const SellScreen({super.key});

  @override
  State<SellScreen> createState() => _SellScreenState();
}

class _SellScreenState extends State<SellScreen> {
  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  static const List<String> conditions = [
    'New',
    'Used',
    'Refurbished',
    'Recycled',
  ];

  static const List<String> categories = [
    'Electronics',
    'Fashion',
    'Home & Furniture',
    'Appliances',
    'Mobiles',
    'Accessories',
    'Sports',
    'Beauty & Care',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _oldPriceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageUrlController = TextEditingController();

  String _selectedCondition = 'Used';
  String _selectedCategory = 'Electronics';
  bool _isPublishing = false;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _oldPriceController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isPublishing = true);
    final price = int.parse(_priceController.text.trim());
    final oldPriceText = _oldPriceController.text.trim();
    final oldPrice = oldPriceText.isEmpty ? price : int.parse(oldPriceText);

    try {
      await ListingsService.addListing(
        name: _nameController.text.trim(),
        condition: _selectedCondition,
        category: _selectedCategory,
        price: price,
        oldPrice: oldPrice,
        description: _descriptionController.text.trim(),
        sellerName: AuthService.displayName,
        imageUrl:
            _imageUrlController.text.trim().isEmpty
                ? null
                : _imageUrlController.text.trim(),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isPublishing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not publish. Please try again.')),
      );
      return;
    }

    if (!mounted) return;

    setState(() => _isPublishing = false);
    _nameController.clear();
    _priceController.clear();
    _oldPriceController.clear();
    _descriptionController.clear();
    _imageUrlController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Your product is now listed on Recart Mart!'),
      ),
    );
  }

  void _confirmDelete(Product product) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete listing?'),
          content: Text('"${product.name}" will be removed from Recart Mart.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                await ListingsService.removeListing(product.id);
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child: const Text(
                'Delete',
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
          'Seller Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold, color: deepNavy),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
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
                    const Icon(
                      Icons.storefront_outlined,
                      size: 48,
                      color: deepNavy,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sell with ${AuthService.displayName}',
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: deepNavy,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'List new, used, refurbished or recycled '
                            'products. Buy • Sell • Recycle',
                            style: TextStyle(color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ValueListenableBuilder<List<Product>>(
                valueListenable: ListingsService.userProducts,
                builder: (context, listings, _) {
                  final totalValue = listings.fold<int>(
                    0,
                    (sum, product) => sum + product.price,
                  );

                  return Row(
                    children: [
                      _StatCard(
                        icon: Icons.inventory_2_outlined,
                        label: 'Active Listings',
                        value: '${listings.length}',
                        color: energyOrange,
                      ),
                      _StatCard(
                        icon: Icons.payments_outlined,
                        label: 'Listings Value',
                        value: formatPrice(totalValue),
                        color: ecoGreen,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 22),
              const Text(
                'Add a Product',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: deepNavy,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Pick the condition first, then the category — '
                'that is what makes Recart Mart different.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 14),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(
                        label: 'Product Name',
                        hint: 'e.g. iPhone 12',
                        icon: Icons.shopping_bag_outlined,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().length < 3) {
                          return 'Please enter the product name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Condition',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: deepNavy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final condition in conditions)
                          ChoiceChip(
                            label: Text(condition),
                            selected: _selectedCondition == condition,
                            selectedColor: ListingsService.colorForCondition(
                              condition,
                            ),
                            labelStyle: TextStyle(
                              color:
                                  _selectedCondition == condition
                                      ? Colors.white
                                      : deepNavy,
                              fontWeight: FontWeight.bold,
                            ),
                            onSelected: (_) {
                              setState(() => _selectedCondition = condition);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      isExpanded: true,
                      decoration: _inputDecoration(
                        label: 'Category',
                        hint: 'Choose a category',
                        icon: Icons.category_outlined,
                      ),
                      items: [
                        for (final category in categories)
                          DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _selectedCategory = value);
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _priceController,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: _inputDecoration(
                              label: 'Price',
                              hint: 'EGP 100',
                              icon: Icons.attach_money,
                            ),
                            validator: (value) {
                              final price = int.tryParse((value ?? '').trim());
                              if (price == null || price <= 0) {
                                return 'Enter a valid price';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _oldPriceController,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: _inputDecoration(
                              label: 'Old Price',
                              hint: 'Optional (EGP)',
                              icon: Icons.discount_outlined,
                            ),
                            validator: (value) {
                              final text = (value ?? '').trim();
                              if (text.isEmpty) return null;
                              final oldPrice = int.tryParse(text);
                              final price = int.tryParse(
                                _priceController.text.trim(),
                              );
                              if (oldPrice == null || oldPrice <= 0) {
                                return 'Enter a valid old price';
                              }
                              if (price != null && oldPrice < price) {
                                return 'Old price must be >= price';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      textInputAction: TextInputAction.done,
                      decoration: _inputDecoration(
                        label: 'Description',
                        hint: 'Describe its condition',
                        icon: Icons.description_outlined,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().length < 10) {
                          return 'Please write a short description';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _imageUrlController,
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.done,
                      decoration: _inputDecoration(
                        label: 'Photo URL (optional)',
                        hint:
                            'https://... (or upload later via Firebase Storage)',
                        icon: Icons.image_outlined,
                      ),
                      validator: (value) {
                        final text = (value ?? '').trim();
                        if (text.isEmpty) return null;
                        final uri = Uri.tryParse(text);
                        if (uri == null ||
                            !(uri.scheme == 'http' || uri.scheme == 'https')) {
                          return 'Enter a valid http(s) image URL';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _isPublishing ? null : _publish,
                        icon:
                            _isPublishing
                                ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                                : const Icon(Icons.publish_outlined),
                        label: const Text(
                          'Publish Product',
                          style: TextStyle(
                            fontSize: 17,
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
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'My Listings',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: deepNavy,
                ),
              ),
              const SizedBox(height: 10),
              ValueListenableBuilder<List<Product>>(
                valueListenable: ListingsService.userProducts,
                builder: (context, listings, _) {
                  if (listings.isEmpty) {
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
                            Icons.storefront_outlined,
                            size: 48,
                            color: energyOrange,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'No listings yet',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: deepNavy,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Publish your first product using the '
                            'form above.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.black54),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: [
                      for (final product in listings)
                        _ListingCard(
                          product: product,
                          onDelete: () => _confirmDelete(product),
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

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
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
    );
  }
}

class _ListingCard extends StatelessWidget {
  final Product product;
  final VoidCallback onDelete;

  const _ListingCard({required this.product, required this.onDelete});

  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductDetailsScreen(product: product),
                ),
              );
            },
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: product.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(product.icon, size: 34, color: product.color),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: deepNavy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${product.condition} • ${product.category}',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 4),
                Text(
                  formatPrice(product.price),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: deepNavy,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, color: energyOrange),
          ),
        ],
      ),
    );
  }
}
