import 'package:flutter/material.dart';

import '../models/product.dart';
import 'product_images.dart';

/// Sample catalogue for the Recart Mart demo.
///
/// The hand-written featured products below keep their original ids.
/// They are followed by a deterministically generated catalogue that
/// guarantees at least 10 products for every condition x category
/// combination (4 conditions x 8 categories), so any filter a user
/// taps shows a full grid. Prices are in EGP.
const List<Product> _featuredProducts = [
  Product(
    id: '1',
    name: 'Samsung Smart TV 43 Inch 4K',
    condition: 'New',
    category: 'Electronics',
    price: 18999,
    oldPrice: 22999,
    rating: 4.8,
    reviews: 1240,
    icon: Icons.tv,
    color: Color(0xFF0B1F44),
    description:
        'Brand new Samsung 43 inch Smart TV with 4K picture quality, built-in streaming apps and voice remote.',
    conditionNote: 'Brand new and sealed with official 2-year warranty.',
    sellerName: 'Nile Electronics',
    sellerRating: 4.9,
    sellerSales: 2310,
  ),
  Product(
    id: '2',
    name: 'MacBook Air M1 256GB',
    condition: 'Refurbished',
    category: 'Electronics',
    price: 32999,
    oldPrice: 41999,
    rating: 4.7,
    reviews: 860,
    icon: Icons.laptop_mac,
    color: Color(0xFF22C55E),
    description:
        'Professionally refurbished MacBook Air M1, tested and cleaned, with excellent performance for study and work. Battery health above 90%.',
    conditionNote:
        'Tested and certified by Recart Mart with 6 months warranty.',
    sellerName: 'Recart Certified',
    sellerRating: 4.9,
    sellerSales: 980,
  ),
  Product(
    id: '3',
    name: 'HP Pavilion 15 Laptop',
    condition: 'Used',
    category: 'Electronics',
    price: 17499,
    oldPrice: 21999,
    rating: 4.5,
    reviews: 312,
    icon: Icons.laptop,
    color: Color(0xFFF57C00),
    description:
        'Used HP Pavilion 15 with Intel Core i5, 8GB RAM and 512GB SSD. Perfect for university, office work and browsing.',
    conditionNote:
        'Used product in very good condition. Battery lasts around 3 hours.',
    sellerName: 'Omar Khaled',
    sellerRating: 4.7,
    sellerSales: 148,
  ),
  Product(
    id: '4',
    name: 'Recycled Bluetooth Speaker',
    condition: 'Recycled',
    category: 'Electronics',
    price: 899,
    oldPrice: 1299,
    rating: 4.6,
    reviews: 205,
    icon: Icons.speaker,
    color: Color(0xFF22C55E),
    description:
        'Portable Bluetooth speaker made with recycled plastic and reclaimed components. Clear sound, 10 hours of playtime.',
    conditionNote: 'Made from recycled materials to reduce e-waste.',
    sellerName: 'Eco Shop Cairo',
    sellerRating: 4.8,
    sellerSales: 430,
  ),
  Product(
    id: '5',
    name: 'Samsung Galaxy A55 5G',
    condition: 'New',
    category: 'Mobiles',
    price: 16499,
    oldPrice: 18999,
    rating: 4.7,
    reviews: 932,
    icon: Icons.smartphone,
    color: Color(0xFF0B1F44),
    description:
        'Brand new Samsung Galaxy A55 with 5G, 120Hz AMOLED display and a 50MP camera. 256GB storage, dual SIM.',
    conditionNote: 'Brand new and sealed with official warranty.',
    sellerName: 'Tech Store Egypt',
    sellerRating: 4.8,
    sellerSales: 3120,
  ),
  Product(
    id: '6',
    name: 'iPhone 12 128GB',
    condition: 'Used',
    category: 'Mobiles',
    price: 16999,
    oldPrice: 21499,
    rating: 4.5,
    reviews: 560,
    icon: Icons.phone_iphone,
    color: Color(0xFFF57C00),
    description:
        'Used iPhone 12 with good battery health (87%), clear camera and smooth performance. No scratches on the screen.',
    conditionNote:
        'Used product sold in its current condition. Check photos before buying.',
    sellerName: 'Ahmed Mohamed',
    sellerRating: 4.8,
    sellerSales: 124,
  ),
  Product(
    id: '7',
    name: 'iPhone 11 128GB',
    condition: 'Refurbished',
    category: 'Mobiles',
    price: 13999,
    oldPrice: 17999,
    rating: 4.6,
    reviews: 745,
    icon: Icons.phone_iphone,
    color: Color(0xFF22C55E),
    description:
        'Refurbished iPhone 11 with a new battery, fully tested camera, Face ID and speakers. Looks and works like new.',
    conditionNote:
        'Professionally refurbished, tested and certified with 6 months warranty.',
    sellerName: 'Recart Certified',
    sellerRating: 4.9,
    sellerSales: 980,
  ),
  Product(
    id: '8',
    name: 'Adidas Essentials Hoodie',
    condition: 'New',
    category: 'Fashion',
    price: 1799,
    oldPrice: 2499,
    rating: 4.7,
    reviews: 410,
    icon: Icons.checkroom,
    color: Color(0xFF0B1F44),
    description:
        'Brand new Adidas hoodie, soft fleece fabric, regular fit. Available in black, grey and navy.',
    conditionNote: 'Brand new with tags and original packaging.',
    sellerName: 'Sport Zone',
    sellerRating: 4.7,
    sellerSales: 860,
  ),
  Product(
    id: '9',
    name: 'Nike Air Force 1',
    condition: 'Used',
    category: 'Fashion',
    price: 2899,
    oldPrice: 4200,
    rating: 4.6,
    reviews: 340,
    icon: Icons.sports_basketball,
    color: Color(0xFFF57C00),
    description:
        'Used Nike Air Force 1, size 42, in very good condition. Clean, comfortable and ready to wear.',
    conditionNote:
        'Used product in very good condition, worn only a few times.',
    sellerName: 'Ahmed Mohamed',
    sellerRating: 4.8,
    sellerSales: 124,
  ),
  Product(
    id: '10',
    name: 'Recycled Denim Jacket',
    condition: 'Recycled',
    category: 'Fashion',
    price: 1199,
    oldPrice: 1699,
    rating: 4.8,
    reviews: 188,
    icon: Icons.checkroom,
    color: Color(0xFF22C55E),
    description:
        'Stylish denim jacket upcycled from recycled jeans. Every piece is unique and helps reduce textile waste.',
    conditionNote:
        'Upcycled from recycled denim. Small colour variations are part of its character.',
    sellerName: 'Green Living EG',
    sellerRating: 4.9,
    sellerSales: 265,
  ),
  Product(
    id: '11',
    name: 'Recycled Tote Bag',
    condition: 'Recycled',
    category: 'Fashion',
    price: 349,
    oldPrice: 499,
    rating: 4.9,
    reviews: 521,
    icon: Icons.shopping_bag_outlined,
    color: Color(0xFF22C55E),
    description:
        'Eco-friendly tote bag made from recycled fabric. Light, strong and perfect for daily shopping and university.',
    conditionNote: 'Made from recycled materials to reduce waste.',
    sellerName: 'Eco Shop Cairo',
    sellerRating: 4.8,
    sellerSales: 430,
  ),
  Product(
    id: '12',
    name: 'Modern LED Table Lamp',
    condition: 'New',
    category: 'Home & Furniture',
    price: 749,
    oldPrice: 999,
    rating: 4.6,
    reviews: 264,
    icon: Icons.lightbulb_outline,
    color: Color(0xFF0B1F44),
    description:
        'Brand new LED table lamp with three light levels and a modern design that fits any desk or bedroom.',
    conditionNote: 'Brand new and sealed with 1-year warranty.',
    sellerName: 'Green Living EG',
    sellerRating: 4.9,
    sellerSales: 265,
  ),
  Product(
    id: '13',
    name: 'Office Chair',
    condition: 'Used',
    category: 'Home & Furniture',
    price: 2450,
    oldPrice: 3800,
    rating: 4.4,
    reviews: 95,
    icon: Icons.chair_outlined,
    color: Color(0xFFF57C00),
    description:
        'Comfortable used office chair with adjustable height, padded seat and good back support. Ideal for studying.',
    conditionNote: 'Used product in good working condition.',
    sellerName: 'Sara Ali',
    sellerRating: 4.7,
    sellerSales: 67,
  ),
  Product(
    id: '14',
    name: 'Refurbished Wooden Desk',
    condition: 'Refurbished',
    category: 'Home & Furniture',
    price: 4999,
    oldPrice: 7200,
    rating: 4.8,
    reviews: 143,
    icon: Icons.desk,
    color: Color(0xFF22C55E),
    description:
        'Solid wooden desk, professionally sanded, repaired and repainted. Spacious top for a laptop and books.',
    conditionNote:
        'Refurbished by local craftsmen and quality checked by Recart Mart.',
    sellerName: 'Green Living EG',
    sellerRating: 4.9,
    sellerSales: 265,
  ),
  Product(
    id: '15',
    name: 'Recycled Storage Boxes (Set of 3)',
    condition: 'Recycled',
    category: 'Home & Furniture',
    price: 449,
    oldPrice: 649,
    rating: 4.7,
    reviews: 377,
    icon: Icons.inventory_2_outlined,
    color: Color(0xFF22C55E),
    description:
        'Set of three storage boxes made from recycled plastic. Stackable, sturdy and perfect for organising any room.',
    conditionNote: 'Made from 100% recycled plastic.',
    sellerName: 'Eco Shop Cairo',
    sellerRating: 4.8,
    sellerSales: 430,
  ),
  Product(
    id: '16',
    name: 'Philips Air Fryer XL',
    condition: 'New',
    category: 'Appliances',
    price: 6499,
    oldPrice: 7999,
    rating: 4.8,
    reviews: 689,
    icon: Icons.kitchen_outlined,
    color: Color(0xFF0B1F44),
    description:
        'Brand new Philips Air Fryer XL, 6.2L capacity, cooks with up to 90% less fat. Digital touch panel.',
    conditionNote: 'Brand new and sealed with official 2-year warranty.',
    sellerName: 'Nile Electronics',
    sellerRating: 4.9,
    sellerSales: 2310,
  ),
  Product(
    id: '17',
    name: 'Toshiba Washing Machine 8kg',
    condition: 'Used',
    category: 'Appliances',
    price: 11999,
    oldPrice: 15500,
    rating: 4.5,
    reviews: 228,
    icon: Icons.local_laundry_service_outlined,
    color: Color(0xFFF57C00),
    description:
        'Used Toshiba 8kg washing machine in good working condition. Quiet motor, multiple wash programs.',
    conditionNote:
        'Used product, fully working. Inspection available before delivery.',
    sellerName: 'Mariam Hassan',
    sellerRating: 4.6,
    sellerSales: 89,
  ),
  Product(
    id: '18',
    name: 'Refurbished LG Refrigerator',
    condition: 'Refurbished',
    category: 'Appliances',
    price: 21999,
    oldPrice: 28499,
    rating: 4.7,
    reviews: 176,
    icon: Icons.kitchen,
    color: Color(0xFF22C55E),
    description:
        'Refurbished LG refrigerator with a replaced compressor and new door seals. Energy saving inverter motor.',
    conditionNote:
        'Professionally refurbished, tested and certified with 1-year warranty.',
    sellerName: 'Recart Certified',
    sellerRating: 4.9,
    sellerSales: 980,
  ),
  Product(
    id: '19',
    name: 'AirPods Pro 2',
    condition: 'New',
    category: 'Accessories',
    price: 10999,
    oldPrice: 13499,
    rating: 4.8,
    reviews: 1530,
    icon: Icons.earbuds,
    color: Color(0xFF0B1F44),
    description:
        'Brand new AirPods Pro 2 with active noise cancellation, clear sound and a comfortable design for daily use.',
    conditionNote: 'Brand new and sealed with official warranty.',
    sellerName: 'Tech Store Egypt',
    sellerRating: 4.8,
    sellerSales: 3120,
  ),
  Product(
    id: '20',
    name: 'Sony WH-1000XM5 Headphones',
    condition: 'Refurbished',
    category: 'Accessories',
    price: 12499,
    oldPrice: 16999,
    rating: 4.8,
    reviews: 642,
    icon: Icons.headphones,
    color: Color(0xFF22C55E),
    description:
        'Refurbished Sony wireless headphones with industry-leading noise cancellation, deep bass and 30 hours battery.',
    conditionNote:
        'Professionally refurbished, tested and certified with warranty.',
    sellerName: 'Recart Certified',
    sellerRating: 4.9,
    sellerSales: 980,
  ),
  Product(
    id: '21',
    name: 'Smart Watch Series 8',
    condition: 'Used',
    category: 'Accessories',
    price: 7999,
    oldPrice: 10999,
    rating: 4.5,
    reviews: 289,
    icon: Icons.watch_outlined,
    color: Color(0xFFF57C00),
    description:
        'Used smart watch with heart-rate and sleep tracking, bright display and a new strap included.',
    conditionNote:
        'Used product in very good condition. Battery lasts a full day.',
    sellerName: 'Omar Khaled',
    sellerRating: 4.7,
    sellerSales: 148,
  ),
  Product(
    id: '22',
    name: 'Adjustable Dumbbells 20kg',
    condition: 'New',
    category: 'Sports',
    price: 3299,
    oldPrice: 4199,
    rating: 4.7,
    reviews: 358,
    icon: Icons.fitness_center,
    color: Color(0xFF0B1F44),
    description:
        'Brand new adjustable dumbbell set up to 20kg. Space-saving design for home workouts.',
    conditionNote: 'Brand new and sealed in original packaging.',
    sellerName: 'Sport Zone',
    sellerRating: 4.7,
    sellerSales: 860,
  ),
  Product(
    id: '23',
    name: 'City Bicycle',
    condition: 'Used',
    category: 'Sports',
    price: 5499,
    oldPrice: 7800,
    rating: 4.6,
    reviews: 117,
    icon: Icons.directions_bike,
    color: Color(0xFFF57C00),
    description:
        'Used city bicycle with 7 gears, new tyres and recently serviced brakes. Ready to ride.',
    conditionNote: 'Used product, serviced and ready to ride.',
    sellerName: 'Sara Ali',
    sellerRating: 4.7,
    sellerSales: 67,
  ),
  Product(
    id: '24',
    name: 'Recycled Yoga Mat',
    condition: 'Recycled',
    category: 'Sports',
    price: 599,
    oldPrice: 849,
    rating: 4.8,
    reviews: 433,
    icon: Icons.self_improvement,
    color: Color(0xFF22C55E),
    description:
        'Non-slip yoga mat made from recycled materials. Extra thick for comfort during yoga and stretching.',
    conditionNote: 'Made from recycled materials to reduce waste.',
    sellerName: 'Eco Shop Cairo',
    sellerRating: 4.8,
    sellerSales: 430,
  ),
  Product(
    id: '25',
    name: 'Vitamin C Skincare Set',
    condition: 'New',
    category: 'Beauty & Care',
    price: 1299,
    oldPrice: 1799,
    rating: 4.7,
    reviews: 512,
    icon: Icons.spa_outlined,
    color: Color(0xFF0B1F44),
    description:
        'Brand new Vitamin C skincare set: cleanser, serum and moisturiser for a healthy daily glow.',
    conditionNote: 'Brand new and sealed. Suitable for all skin types.',
    sellerName: 'Beauty House',
    sellerRating: 4.8,
    sellerSales: 740,
  ),
  Product(
    id: '26',
    name: 'Refurbished Hair Straightener',
    condition: 'Refurbished',
    category: 'Beauty & Care',
    price: 1099,
    oldPrice: 1599,
    rating: 4.5,
    reviews: 196,
    icon: Icons.face_retouching_natural,
    color: Color(0xFF22C55E),
    description:
        'Refurbished ceramic hair straightener with fast heating and adjustable temperature. Fully tested.',
    conditionNote:
        'Professionally refurbished, tested and certified with warranty.',
    sellerName: 'Recart Certified',
    sellerRating: 4.9,
    sellerSales: 980,
  ),
  Product(
    id: '27',
    name: 'Recycled Makeup Bag',
    condition: 'Recycled',
    category: 'Beauty & Care',
    price: 299,
    oldPrice: 429,
    rating: 4.8,
    reviews: 264,
    icon: Icons.shopping_bag_outlined,
    color: Color(0xFF22C55E),
    description:
        'Cute makeup bag sewn from recycled fabric with a secure zip and inner pocket.',
    conditionNote: 'Handmade from recycled fabric.',
    sellerName: 'Green Living EG',
    sellerRating: 4.9,
    sellerSales: 265,
  ),
];

/// Full catalogue: featured products first, then the generated range.
final List<Product> sampleProducts = [
  ..._featuredProducts,
  ..._generatedProducts(),
];

class _CatalogueItem {
  final String name;
  final int basePrice;

  const _CatalogueItem(this.name, this.basePrice);
}

const List<String> _conditions = ['New', 'Used', 'Refurbished', 'Recycled'];

const Map<String, double> _conditionPriceFactor = {
  'New': 1.0,
  'Refurbished': 0.72,
  'Used': 0.55,
  'Recycled': 0.42,
};

const Map<String, Color> _conditionColors = {
  'New': Color(0xFF0B1F44),
  'Used': Color(0xFFF57C00),
  'Refurbished': Color(0xFF22C55E),
  'Recycled': Color(0xFF22C55E),
};

const Map<String, String> _conditionNotes = {
  'New': 'Brand new and sealed with official warranty.',
  'Used': 'Used product in good condition. Photos show the actual item.',
  'Refurbished':
      'Professionally refurbished, tested and certified with warranty.',
  'Recycled': 'Made from recycled materials to reduce waste.',
};

const List<String> _sellers = [
  'Tech Store Egypt',
  'Nile Electronics',
  'Recart Certified',
  'Eco Shop Cairo',
  'Green Living EG',
  'Ahmed Mohamed',
  'Sara Ali',
  'Omar Khaled',
  'Mariam Hassan',
  'Sport Zone',
  'Beauty House',
  'Cairo Deals',
];

const Map<String, IconData> _categoryIcons = {
  'Electronics': Icons.laptop_mac,
  'Fashion': Icons.checkroom,
  'Home & Furniture': Icons.chair_outlined,
  'Appliances': Icons.local_laundry_service_outlined,
  'Mobiles': Icons.smartphone,
  'Accessories': Icons.headphones,
  'Sports': Icons.sports_basketball,
  'Beauty & Care': Icons.spa_outlined,
};

/// Ten realistic products per category, with a typical new price in EGP.
const Map<String, List<_CatalogueItem>> _cataloguePools = {
  'Electronics': [
    _CatalogueItem('Samsung 55 Inch Crystal UHD TV', 27999),
    _CatalogueItem('LG 43 Inch Smart TV', 17499),
    _CatalogueItem('MacBook Air M2 256GB', 54999),
    _CatalogueItem('Dell Inspiron 15 Laptop', 28999),
    _CatalogueItem('Lenovo IdeaPad Slim 3', 21999),
    _CatalogueItem('HP Pavilion Gaming Laptop', 38999),
    _CatalogueItem('Sony Bravia 50 Inch TV', 31999),
    _CatalogueItem('Apple iPad 10th Generation', 23499),
    _CatalogueItem('Samsung Galaxy Tab A9', 11999),
    _CatalogueItem('PlayStation 5 Console', 32999),
  ],
  'Mobiles': [
    _CatalogueItem('iPhone 13 128GB', 31499),
    _CatalogueItem('iPhone 14 128GB', 36499),
    _CatalogueItem('iPhone 15 128GB', 42499),
    _CatalogueItem('Samsung Galaxy S23', 33999),
    _CatalogueItem('Samsung Galaxy A35 5G', 14499),
    _CatalogueItem('Xiaomi Redmi Note 13', 9499),
    _CatalogueItem('Oppo Reno 11', 16999),
    _CatalogueItem('Realme 12 Pro', 13999),
    _CatalogueItem('Vivo V30', 18499),
    _CatalogueItem('Honor X9b', 12999),
  ],
  'Fashion': [
    _CatalogueItem('Nike Air Max Sneakers', 6499),
    _CatalogueItem('Adidas Ultraboost Shoes', 7299),
    _CatalogueItem('Zara Denim Jacket', 2899),
    _CatalogueItem('H&M Cotton Hoodie', 1499),
    _CatalogueItem("Levi's 501 Jeans", 3499),
    _CatalogueItem('Puma Running Shoes', 4299),
    _CatalogueItem('Tommy Hilfiger Polo Shirt', 2799),
    _CatalogueItem('Mango Summer Dress', 2199),
    _CatalogueItem('Skechers Go Walk Shoes', 3899),
    _CatalogueItem('Converse Chuck Taylor', 2999),
  ],
  'Home & Furniture': [
    _CatalogueItem('IKEA Malm Bed Frame', 12499),
    _CatalogueItem('Wooden Dining Table 6 Chairs', 18999),
    _CatalogueItem('Fabric Sofa 3-Seater', 22999),
    _CatalogueItem('Bookshelf 5-Tier', 4499),
    _CatalogueItem('Home Office Desk', 5999),
    _CatalogueItem('Ergonomic Office Chair', 5499),
    _CatalogueItem('Wardrobe 2-Door', 13999),
    _CatalogueItem('Marble Coffee Table', 4799),
    _CatalogueItem('TV Stand Unit', 6499),
    _CatalogueItem('Carpet 160x230 cm', 3899),
  ],
  'Appliances': [
    _CatalogueItem('Samsung Washing Machine 9kg', 28499),
    _CatalogueItem('LG Refrigerator 450L', 42999),
    _CatalogueItem('Sharp Microwave 25L', 6499),
    _CatalogueItem('Philips Air Fryer XL', 6499),
    _CatalogueItem('Tornado Air Conditioner 1.5HP', 32499),
    _CatalogueItem('Bosch Dishwasher', 36499),
    _CatalogueItem('Kenwood Kitchen Machine', 11999),
    _CatalogueItem('Panasonic Vacuum Cleaner', 7499),
    _CatalogueItem('Fresh Electric Oven 65L', 13499),
    _CatalogueItem('Braun Blender 1000W', 4299),
  ],
  'Accessories': [
    _CatalogueItem('AirPods Pro 2nd Generation', 10999),
    _CatalogueItem('Sony WH-1000XM4 Headphones', 13499),
    _CatalogueItem('Apple Watch SE', 13499),
    _CatalogueItem('Samsung Galaxy Watch 6', 11999),
    _CatalogueItem('Anker Power Bank 20000mAh', 1499),
    _CatalogueItem('JBL Tune Wireless Headphones', 3499),
    _CatalogueItem('Ray-Ban Aviator Sunglasses', 5499),
    _CatalogueItem('Genuine Leather Wallet', 899),
    _CatalogueItem('Laptop Backpack Anti-Theft', 1299),
    _CatalogueItem('Logitech Wireless Mouse', 999),
  ],
  'Sports': [
    _CatalogueItem('Mountain Bike 27.5 Inch', 14999),
    _CatalogueItem('Electric Treadmill', 28999),
    _CatalogueItem('Adjustable Dumbbells 24kg', 4499),
    _CatalogueItem('Yoga Mat Pro 6mm', 749),
    _CatalogueItem('Adidas Football Size 5', 1299),
    _CatalogueItem('Wilson Tennis Racket', 5499),
    _CatalogueItem('Everlast Boxing Gloves', 1799),
    _CatalogueItem('Camping Tent 4-Person', 6499),
    _CatalogueItem('Resistance Bands Set', 599),
    _CatalogueItem('Spalding Basketball', 1499),
  ],
  'Beauty & Care': [
    _CatalogueItem('CeraVe Moisturising Cream', 649),
    _CatalogueItem('The Ordinary Niacinamide Serum', 549),
    _CatalogueItem('Philips Hair Dryer', 1899),
    _CatalogueItem('Braun Silk-epil Epilator', 4499),
    _CatalogueItem("L'Oreal Shampoo and Conditioner Set", 449),
    _CatalogueItem('Nivea Body Lotion 400ml', 279),
    _CatalogueItem('Maybelline Lash Sensational Mascara', 399),
    _CatalogueItem('MAC Matte Lipstick', 949),
    _CatalogueItem('Oral-B Electric Toothbrush', 2499),
    _CatalogueItem('Hugo Boss Perfume 100ml', 3999),
  ],
};

String _descriptionFor(String name, String condition, String category) {
  switch (condition) {
    case 'New':
      return 'Brand new $name, sealed in its original packaging with '
          'official warranty. A great pick in $category.';
    case 'Refurbished':
      return 'Refurbished $name, professionally repaired, cleaned and '
          'fully tested by Recart Certified technicians. Works like new '
          'for a much lower price.';
    case 'Recycled':
      return 'Eco-friendly $name made with recycled and upcycled '
          'materials. Same quality, less waste for the planet.';
    case 'Used':
    default:
      return 'Used $name in good working condition, sold by a verified '
          'Recart Mart seller. A smart way to save money in $category.';
  }
}

int _roundPrice(double value) {
  final rounded = (value / 100).round() * 100 - 1;
  return rounded < 99 ? 99 : rounded;
}

/// Deterministic catalogue: 10 products for every condition x category
/// combination (320 products), with stable ids and prices. No randomness,
/// so the catalogue is identical on every app restart.
List<Product> _generatedProducts() {
  final products = <Product>[];
  var index = 0;

  var categoryIndex = 0;
  for (final entry in _cataloguePools.entries) {
    final category = entry.key;
    final pool = entry.value;

    for (final condition in _conditions) {
      for (var i = 0; i < pool.length; i++) {
        final item = pool[i];
        final factor = _conditionPriceFactor[condition]!;
        // Small deterministic variation so prices do not look cloned.
        final variation = 1 + (((index * 7) % 5) - 2) * 0.03;
        final price = _roundPrice(item.basePrice * factor * variation);
        final discount = 12 + (index * 11) % 28; // 12% - 39%
        final oldPrice = _roundPrice(price / (1 - discount / 100));
        final seller = _sellers[index % _sellers.length];

        products.add(
          Product(
            id: 'gen-$categoryIndex-$condition-$i',
            name:
                condition == 'Recycled' &&
                        !item.name.toLowerCase().contains('recycled')
                    ? 'Recycled ${item.name}'
                    : item.name,
            condition: condition,
            category: category,
            price: price,
            oldPrice: oldPrice > price ? oldPrice : price + 100,
            rating: double.parse(
              (4.3 + ((index * 37) % 7) / 10).toStringAsFixed(1),
            ),
            reviews: 40 + (index * 53) % 900,
            icon: _categoryIcons[category]!,
            color: _conditionColors[condition]!,
            description: _descriptionFor(item.name, condition, category),
            conditionNote: _conditionNotes[condition]!,
            sellerName: seller,
            sellerRating: double.parse(
              (4.5 + ((index * 29) % 5) / 10).toStringAsFixed(1),
            ),
            sellerSales: 60 + (index * 97) % 2400,
            imageUrl: productImageUrlFor(
              id: 'gen-$categoryIndex-$condition-$i',
              name: item.name,
              category: category,
            ),
          ),
        );
        index++;
      }
    }
    categoryIndex++;
  }

  return products;
}
