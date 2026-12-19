/// Real product photos for the ReCart Mart catalogue.
///
/// Every product gets a stable, publicly accessible photo URL:
/// keyword-matched when the product name tells us what it is
/// (TV, laptop, sneakers, sofa...), otherwise a deterministic pick
/// from its category pool so cards in the same category do not all
/// look identical. The same product always resolves to the same
/// photo, on every device and after every restart.
///
/// Firestore documents seeded before photos existed have no
/// `imageUrl`; this fallback is what makes those products show a
/// real photo anyway, and re-running the seed backfills the field.
String productImageUrlFor({
  required String id,
  required String name,
  required String category,
}) {
  final lower = name.toLowerCase();
  for (final entry in _keywordImages.entries) {
    if (lower.contains(entry.key)) return _url(entry.value);
  }
  final pool = _categoryImages[category] ?? _categoryImages['Electronics']!;
  var hash = 0;
  for (final unit in '$id|$name'.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return _url(pool[hash % pool.length]);
}

String _url(String photoId) =>
    'https://images.unsplash.com/photo-$photoId'
    '?auto=format&fit=crop&w=800&q=80';

const Map<String, String> _keywordImages = {
  'tv': '1593359677879-a4bb92f829d1',
  'macbook': '1517336714731-489689fd1ca8',
  'laptop': '1496181133206-80ce9b88a853',
  'ipad': '1544244015-0df4b3ffc6b0',
  'tablet': '1544244015-0df4b3ffc6b0',
  'playstation': '1606813907291-d86efa9b94db',
  'console': '1606813907291-d86efa9b94db',
  'headphone': '1505740420928-5e560c06d30e',
  'airpods': '1606220945770-b5b6c2c55bf1',
  'earbud': '1590658268037-6bf12165a8df',
  'speaker': '1608043152269-423dbba4e7e1',
  'camera': '1526170375885-4d8ecf77b99f',
  'iphone': '1510557880182-3d4d3cba35a5',
  'galaxy': '1610945415295-d9bbf067e59c',
  'redmi': '1598327105666-5b89351aff97',
  'phone': '1511707171634-5f897ff02aa9',
  'sneaker': '1542291026-7eec264c27ff',
  'shoe': '1549298916-b41d501d3772',
  'jacket': '1551028719-00167b16eac5',
  'hoodie': '1556821840-3a63f95609a7',
  'jeans': '1542272604-787c3835535d',
  'dress': '1595777457583-95e059d581b8',
  'polo': '1586363104862-3a5e2ab60d99',
  'shirt': '1521572163474-6864f9cf17ab',
  'sofa': '1555041469-a586c61ea9bc',
  'chair': '1506439773649-6e0eb8cfb237',
  'desk': '1518455027359-f3f8164ba6bd',
  'table': '1538688525198-9b88f6f53126',
  'bed': '1505693416388-ac5ce068fe85',
  'wardrobe': '1558997519-83ea9252edf8',
  'bookshelf': '1594620302200-9a762244a156',
  'carpet': '1600166898405-da9535204843',
  'washing': '1626806819282-2c1dc01a5e0c',
  'refrigerator': '1571175443880-49e1d25b2bc5',
  'fridge': '1571175443880-49e1d25b2bc5',
  'microwave': '1574269909862-7e1d70bb8078',
  'air fryer': '1626074353765-517a681e40be',
  'air conditioner': '1585515320310-259814833e62',
  'dishwasher': '1581622558663-b2e33377dfb2',
  'kitchen': '1556911220-bff31c812dba',
  'vacuum': '1558317374-067fb5f30001',
  'oven': '1585515320310-259814833e62',
  'blender': '1570222094114-d054a817e56b',
  'watch': '1523275335684-37898b6baf30',
  'sunglasses': '1572635196237-14b3f281503f',
  'wallet': '1627123424574-724758594e93',
  'backpack': '1553062407-98eeb64c6a62',
  'bag': '1547949003-9792a18a2601',
  'mouse': '1527864550417-7fd91fc51a46',
  'power bank': '1609091839311-d5365f9ff1c5',
  'bike': '1485965120184-e220f721d03e',
  'treadmill': '1538805060514-97d9cc17730c',
  'dumbbell': '1638536532686-d610adfc8e5c',
  'yoga': '1592432678016-e910b452f9a2',
  'football': '1614632537423-1e6c2e7e0aab',
  'tennis': '1554068865-24cecd4e34b8',
  'boxing': '1549719386-74dfcbf7dbed',
  'tent': '1504280390367-361c6d9f38f4',
  'basketball': '1546519638-68e109498ffc',
  'perfume': '1541643600914-78b084683601',
  'lipstick': '1586495777744-4413f21062fa',
  'mascara': '1631730359585-38a4935cbec4',
  'serum': '1620916566398-39f1143ab7be',
  'cream': '1608571423902-eed4a5ad8108',
  'shampoo': '1556228720-195a672e8a03',
  'lotion': '1571781926291-c477ebfd024b',
  'toothbrush': '1559671218-8b5b2b0c0e0a',
  'hair dryer': '1522338242992-e1a54906a8da',
  'makeup': '1596462502278-27bfdc403348',
};

const Map<String, List<String>> _categoryImages = {
  'Electronics': [
    '1496181133206-80ce9b88a853',
    '1505740420928-5e560c06d30e',
    '1526170375885-4d8ecf77b99f',
    '1593642632823-8f785ba67e45',
    '1593784991095-a205069470b6',
    '1550009158-9ebf69173e03',
  ],
  'Mobiles': [
    '1511707171634-5f897ff02aa9',
    '1580910051074-3eb694886505',
    '1565849904461-04a58ad377e0',
    '1601784551446-20c9e07cdbdb',
    '1510557880182-3d4d3cba35a5',
    '1598327105666-5b89351aff97',
  ],
  'Fashion': [
    '1445205170230-053b83016050',
    '1542291026-7eec264c27ff',
    '1521572163474-6864f9cf17ab',
    '1483985988355-763728e1935b',
    '1491553895911-0055eca6402d',
    '1441986300917-64674bd600d8',
  ],
  'Home & Furniture': [
    '1555041469-a586c61ea9bc',
    '1586023492125-27b2c045efd7',
    '1506439773649-6e0eb8cfb237',
    '1493663284031-b7e3aefcae8e',
    '1519710164239-da123dc03ef4',
    '1567538096630-e0c55bd6374c',
  ],
  'Appliances': [
    '1556911220-bff31c812dba',
    '1585515320310-259814833e62',
    '1571175443880-49e1d25b2bc5',
    '1626806819282-2c1dc01a5e0c',
    '1574269909862-7e1d70bb8078',
    '1584589167171-541ce45f1eea',
  ],
  'Accessories': [
    '1523275335684-37898b6baf30',
    '1572635196237-14b3f281503f',
    '1553062407-98eeb64c6a62',
    '1505740420928-5e560c06d30e',
    '1556306535-0f09a537f0a3',
    '1584917865442-de89df76afd3',
  ],
  'Sports': [
    '1517649763962-0c623066013b',
    '1571019613454-1cb2f99b2d8b',
    '1461896836934-ffe607ba8211',
    '1517836357463-d25dfeac3438',
    '1546519638-68e109498ffc',
    '1574680096145-d05b474e2155',
  ],
  'Beauty & Care': [
    '1596462502278-27bfdc403348',
    '1522335789203-aabd1fc54bc9',
    '1571781926291-c477ebfd024b',
    '1556228720-195a672e8a03',
    '1512496015851-a90fb38ba796',
    '1487412947147-5cebf100ffc2',
  ],
};
