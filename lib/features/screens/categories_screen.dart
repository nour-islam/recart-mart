import 'package:flutter/material.dart';
import 'products_screen.dart';
import 'search_screen.dart';

class CategoriesScreen extends StatefulWidget {
  final String initialCondition;

  const CategoriesScreen({super.key, this.initialCondition = 'All'});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  static const Color deepNavy = Color(0xFF0B1F44);
  static const Color energyOrange = Color(0xFFF57C00);
  static const Color ecoGreen = Color(0xFF22C55E);

  late String selectedCondition;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _categoryKey = GlobalKey();

  final List<_Condition> conditions = const [
    _Condition(
      name: 'New',
      label: 'New Products',
      icon: Icons.shopping_bag_outlined,
      color: deepNavy,
    ),
    _Condition(
      name: 'Used',
      label: 'Used Products',
      icon: Icons.autorenew,
      color: energyOrange,
    ),
    _Condition(
      name: 'Refurbished',
      label: 'Refurbished Products',
      icon: Icons.recycling,
      color: ecoGreen,
    ),
    _Condition(
      name: 'Recycled',
      label: 'Recycled Goods',
      icon: Icons.eco_outlined,
      color: ecoGreen,
    ),
  ];

  final List<_Category> categories = const [
    _Category('Electronics', Icons.laptop_mac, deepNavy),
    _Category('Fashion', Icons.checkroom, energyOrange),
    _Category('Home &\nFurniture', Icons.chair_outlined, energyOrange),
    _Category('Appliances', Icons.local_laundry_service_outlined, deepNavy),
    _Category('Mobiles', Icons.smartphone, ecoGreen),
    _Category('Accessories', Icons.headphones, deepNavy),
    _Category('Sports', Icons.sports_basketball, energyOrange),
    _Category('Beauty &\nCare', Icons.spa_outlined, ecoGreen),
  ];

  @override
  void initState() {
    super.initState();
    selectedCondition = widget.initialCondition;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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
          'Categories',
          style: TextStyle(fontWeight: FontWeight.bold, color: deepNavy),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              );
            },
            icon: const Icon(Icons.search, color: deepNavy),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              const Text(
                'Shop by Condition',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: deepNavy,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Choose new, used, refurbished or recycled products.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 14),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: conditions.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 132,
                ),
                itemBuilder: (context, index) {
                  final condition = conditions[index];
                  final isSelected = selectedCondition == condition.name;

                  return InkWell(
                    onTap: () {
                      setState(() {
                        selectedCondition = condition.name;
                      });
                      final target = _categoryKey.currentContext;
                      if (target != null) {
                        Scrollable.ensureVisible(
                          target,
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeOut,
                        );
                      }
                    },
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color:
                            isSelected
                                ? condition.color.withValues(alpha: 0.16)
                                : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color:
                              isSelected
                                  ? condition.color
                                  : Colors.grey.shade200,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                condition.icon,
                                size: 30,
                                color: condition.color,
                              ),
                              const Spacer(),
                              if (isSelected)
                                Icon(
                                  Icons.check_circle,
                                  color: condition.color,
                                ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            condition.label,
                            style: const TextStyle(
                              fontSize: 15,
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
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    setState(() => selectedCondition = 'All');
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => const ProductsScreen(
                              condition: 'All',
                              category: 'All',
                            ),
                      ),
                    );
                  },
                  child: const Text('Show All Products'),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                selectedCondition == 'All'
                    ? 'Shop by Category'
                    : '$selectedCondition Products by Category',
                key: _categoryKey,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: deepNavy,
                ),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: categories.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 144,
                ),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final categoryName = category.name.replaceAll('\n', ' ');

                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => ProductsScreen(
                                condition: selectedCondition,
                                category: categoryName,
                              ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              color: category.color.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              category.icon,
                              size: 32,
                              color: category.color,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            category.name,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              height: 1.2,
                              color: deepNavy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () {
                  setState(() => selectedCondition = 'Recycled');
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => const ProductsScreen(
                            condition: 'Recycled',
                            category: 'All',
                          ),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE7F8EE), Color(0xFFFFF1E2)],
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.eco, size: 42, color: ecoGreen),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Go Green',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: deepNavy,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Buy used. Reduce waste.',
                              style: TextStyle(color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios, size: 18, color: deepNavy),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Popular Brands',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: deepNavy,
                ),
              ),
              const SizedBox(height: 12),
              const Row(
                children: [
                  _BrandCard('Samsung'),
                  _BrandCard('iPhone'),
                  _BrandCard('Sony'),
                  _BrandCard('Nike'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Condition {
  final String name;
  final String label;
  final IconData icon;
  final Color color;

  const _Condition({
    required this.name,
    required this.label,
    required this.icon,
    required this.color,
  });
}

class _Category {
  final String name;
  final IconData icon;
  final Color color;

  const _Category(this.name, this.icon, this.color);
}

class _BrandCard extends StatelessWidget {
  final String name;

  const _BrandCard(this.name);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => SearchScreen(initialQuery: name)),
          );
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 58,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Center(
            child: Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF0B1F44),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
