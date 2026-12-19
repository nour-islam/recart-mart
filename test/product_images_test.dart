import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recart_mart/data/product_images.dart';
import 'package:recart_mart/data/products_data.dart';
import 'package:recart_mart/models/product.dart';

Product make({
  required String id,
  required String name,
  String category = 'Appliances',
  String? imageUrl,
}) {
  return Product(
    id: id,
    name: name,
    condition: 'New',
    category: category,
    price: 100,
    oldPrice: 200,
    rating: 4.5,
    reviews: 10,
    icon: Icons.shopping_bag,
    color: Colors.orange,
    description: 'd',
    conditionNote: 'n',
    sellerName: 'Seller',
    sellerRating: 4.5,
    sellerSales: 5,
    imageUrl: imageUrl,
  );
}

const conditions = ['New', 'Used', 'Refurbished', 'Recycled'];
const categories = [
  'Electronics',
  'Mobiles',
  'Fashion',
  'Accessories',
  'Home & Furniture',
  'Appliances',
  'Sports',
  'Beauty & Care',
];

void main() {
  group('photo subject matches product type', () {
    final cases = <(String, String, String)>[
      ('Philips Air Fryer XL', 'Appliances', 'airFryer'),
      ('Modern LED Table Lamp', 'Home & Furniture', 'lamp'),
      ('TV Stand Unit', 'Home & Furniture', 'tvStand'),
      ('Samsung 55 Inch Crystal UHD TV', 'Electronics', 'tv'),
      ('Samsung Galaxy Tab A9', 'Electronics', 'tablet'),
      ('Apple iPad 10th Generation', 'Electronics', 'tablet'),
      ('Anker Power Bank 20000mAh', 'Accessories', 'powerBank'),
      ('AirPods Pro 2', 'Accessories', 'airpods'),
      ('Samsung Galaxy Watch 6', 'Accessories', 'smartwatch'),
      ('Recycled Tote Bag', 'Fashion', 'toteBag'),
      ('Recycled Makeup Bag', 'Beauty & Care', 'makeupBag'),
      ('Recycled Denim Jacket', 'Fashion', 'denimJacket'),
      ('Recycled Storage Boxes (Set of 3)', 'Home & Furniture', 'storageBoxes'),
      ('Tornado Air Conditioner 1.5HP', 'Appliances', 'airConditioner'),
      ('Fresh Electric Oven 65L', 'Appliances', 'oven'),
      ('Braun Blender 1000W', 'Appliances', 'blender'),
      ('Kenwood Kitchen Machine', 'Appliances', 'standMixer'),
      ('Sharp Microwave 25L', 'Appliances', 'microwave'),
      ('Electric Treadmill', 'Sports', 'treadmill'),
      ('Resistance Bands Set', 'Sports', 'resistanceBands'),
      ('Braun Silk-epil Epilator', 'Beauty & Care', 'epilator'),
      ('Refurbished Hair Straightener', 'Beauty & Care', 'hairStraightener'),
      ('Philips Hair Dryer', 'Beauty & Care', 'hairDryer'),
      ('Maybelline Lash Sensational Mascara', 'Beauty & Care', 'mascara'),
      ('Oral-B Electric Toothbrush', 'Beauty & Care', 'toothbrush'),
      ('Vitamin C Skincare Set', 'Beauty & Care', 'skincareSet'),
      ('Ergonomic Office Chair', 'Home & Furniture', 'officeChair'),
      ('Wooden Dining Table 6 Chairs', 'Home & Furniture', 'diningTable'),
      ('Marble Coffee Table', 'Home & Furniture', 'coffeeTable'),
      ('iPhone 15 128GB', 'Mobiles', 'iphone'),
      ('Samsung Galaxy A55 5G', 'Mobiles', 'galaxyPhone'),
      ('Xiaomi Redmi Note 13', 'Mobiles', 'redmi'),
      ('Nike Air Force 1', 'Fashion', 'sneakersNike'),
      ('Converse Chuck Taylor', 'Fashion', 'sneakers'),
      ('PlayStation 5 Console', 'Electronics', 'console'),
      ('MacBook Air M2 256GB', 'Electronics', 'macbook'),
      ('Dell Inspiron 15 Laptop', 'Electronics', 'laptop'),
    ];
    for (final (name, category, type) in cases) {
      test('$name -> $type', () {
        expect(productImageTypeFor(name: name, category: category), type);
      });
    }
  });

  test('every catalogue product has a photo and counts are unchanged', () {
    expect(sampleProducts.length, 347);
    final distinct = <String>{};
    for (final p in sampleProducts) {
      expect(p.displayImageUrl, startsWith('https://'));
      distinct.add(p.displayImageUrl);
    }
    expect(distinct.length, greaterThan(100));
    for (final condition in conditions) {
      for (final category in categories) {
        final count =
            sampleProducts
                .where(
                  (p) => p.condition == condition && p.category == category,
                )
                .length;
        expect(
          count,
          greaterThanOrEqualTo(10),
          reason: '$condition / $category',
        );
      }
    }
  });

  test('same product name in different conditions varies its photo', () {
    final urls = {
      for (final c in conditions)
        productImageUrlFor(
          id: 'gen-4-$c-3',
          name: 'Philips Air Fryer XL',
          category: 'Appliances',
        ),
    };
    expect(urls.length, greaterThan(1));
  });

  test('wrong Firestore imageUrl on a catalogue product is repaired', () {
    final p = make(
      id: 'gen-4-New-3',
      name: 'Philips Air Fryer XL',
      imageUrl: 'https://example.com/grilled-chicken.jpg',
    );
    expect(p.displayImageUrl, isNot(contains('grilled-chicken')));
    expect(
      p.displayImageUrl,
      productImageUrlFor(id: p.id, name: p.name, category: p.category),
    );
  });

  test('seller listing keeps its own uploaded image', () {
    final p = make(
      id: 'user-123456',
      name: 'Philips Air Fryer XL',
      imageUrl: 'https://example.com/my-own-photo.jpg',
    );
    expect(p.displayImageUrl, 'https://example.com/my-own-photo.jpg');
  });

  test('seller listing without image falls back to type photo', () {
    final p = make(id: 'user-123456', name: 'Philips Air Fryer XL');
    expect(p.displayImageUrl, startsWith('https://images.pexels.com/'));
  });
}
