// Real product photos for the ReCart Mart catalogue, matched by
// product TYPE (not just category): a TV shows a TV, an air fryer
// shows an air fryer, a tote bag shows a tote bag. Each type has
// several verified photos and the variant is picked deterministically
// from the product id, so the same product in New / Used /
// Refurbished / Recycled does not show the identical photo four
// times, and every device resolves the same product to the same
// photo. Sources: Unsplash + Pexels stable CDN URLs, each one
// visually checked against its product type.
//
// Firestore documents seeded earlier may contain wrong `imageUrl`
// values; catalogue products (featured ids and `gen-...` ids)
// therefore always derive their photo from this corrected mapping
// (see Product.displayImageUrl), and re-running the seed writes the
// corrected URLs back into Firestore. Seller listings keep their
// own uploaded image.

/// The product type key used for photo matching, e.g. `airFryer`.
/// Exposed for tests so a name can never silently drift to a
/// wrong-subject photo again.
String productImageTypeFor({required String name, required String category}) {
  final lower = name.toLowerCase();
  for (final rule in _rules) {
    for (final keyword in rule.$1) {
      if (lower.contains(keyword)) return rule.$2;
    }
  }
  return _categoryTypes[category] ?? 'laptop';
}

bool isCatalogueProductId(String id) =>
    id.startsWith('gen-') || int.tryParse(id) != null;

String productImageUrlFor({
  required String id,
  required String name,
  required String category,
}) {
  final type = productImageTypeFor(name: name, category: category);
  final pool = _typeImages[type]!;
  var hash = 0;
  for (final unit in '$id|$name'.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return _url(pool[hash % pool.length]);
}

String _url(String ref) {
  if (ref.startsWith('p:')) {
    final id = ref.substring(2);
    return 'https://images.pexels.com/photos/$id/pexels-photo-$id.jpeg'
        '?auto=compress&cs=tinysrgb&w=900&h=675&fit=crop';
  }
  return 'https://images.unsplash.com/photo-${ref.substring(2)}'
      '?auto=format&fit=crop&crop=entropy&w=900&h=675&q=80';
}

const List<(List<String>, String)> _rules = [
  (['makeup bag'], 'makeupBag'),
  (['tote bag'], 'toteBag'),
  (['storage box'], 'storageBoxes'),
  (['table lamp', 'lamp'], 'lamp'),
  (['tv stand'], 'tvStand'),
  (['dining table'], 'diningTable'),
  (['coffee table'], 'coffeeTable'),
  (['air fryer'], 'airFryer'),
  (['air conditioner'], 'airConditioner'),
  (['washing machine'], 'washingMachine'),
  (['refrigerator', 'fridge'], 'refrigerator'),
  (['microwave'], 'microwave'),
  (['dishwasher'], 'dishwasher'),
  (['kitchen machine', 'stand mixer'], 'standMixer'),
  (['vacuum'], 'vacuum'),
  (['electric oven', 'oven'], 'oven'),
  (['blender'], 'blender'),
  (['hair straightener', 'straightener'], 'hairStraightener'),
  (['hair dryer'], 'hairDryer'),
  (['epilator'], 'epilator'),
  (['toothbrush'], 'toothbrush'),
  (['power bank'], 'powerBank'),
  (
    ['smart watch', 'smartwatch', 'apple watch', 'galaxy watch', 'watch'],
    'smartwatch',
  ),
  (['airpods'], 'airpods'),
  (['earbud'], 'earbuds'),
  (['headphone'], 'headphones'),
  (['playstation', 'console'], 'console'),
  (['ipad', 'galaxy tab', 'tablet'], 'tablet'),
  (['macbook'], 'macbook'),
  (['laptop', 'ideapad', 'inspiron', 'pavilion'], 'laptop'),
  (['tv', 'television'], 'tv'),
  (['iphone'], 'iphone'),
  (['galaxy'], 'galaxyPhone'),
  (['redmi', 'xiaomi'], 'redmi'),
  (['oppo', 'realme', 'vivo', 'honor', 'phone'], 'smartphone'),
  (['nike', 'air force', 'air max'], 'sneakersNike'),
  (['sneaker', 'shoes', 'shoe', 'ultraboost', 'converse'], 'sneakers'),
  (['denim jacket'], 'denimJacket'),
  (['jacket'], 'jacket'),
  (['hoodie'], 'hoodie'),
  (['jeans'], 'jeans'),
  (['dress'], 'dress'),
  (['polo'], 'polo'),
  (['shirt'], 'shirt'),
  (['sofa'], 'sofa'),
  (['office chair', 'ergonomic'], 'officeChair'),
  (['chair'], 'chair'),
  (['bookshelf'], 'bookshelf'),
  (['wardrobe'], 'wardrobe'),
  (['bed frame', 'bed'], 'bed'),
  (['carpet'], 'carpet'),
  (['desk'], 'desk'),
  (['table'], 'coffeeTable'),
  (['sunglasses'], 'sunglasses'),
  (['wallet'], 'wallet'),
  (['backpack'], 'backpack'),
  (['bag'], 'handbag'),
  (['mouse'], 'mouse'),
  (['speaker'], 'speaker'),
  (['camera'], 'camera'),
  (['treadmill'], 'treadmill'),
  (['dumbbell'], 'dumbbells'),
  (['yoga mat'], 'yogaMat'),
  (['football'], 'football'),
  (['tennis racket'], 'tennisRacket'),
  (['boxing'], 'boxingGloves'),
  (['tent'], 'tent'),
  (['basketball'], 'basketball'),
  (['resistance bands'], 'resistanceBands'),
  (['bicycle', 'bike'], 'bike'),
  (['perfume'], 'perfume'),
  (['lipstick'], 'lipstick'),
  (['mascara'], 'mascara'),
  (['serum'], 'serum'),
  (['skincare set'], 'skincareSet'),
  (['moisturising cream', 'moisturizing cream', 'cream'], 'cream'),
  (['shampoo'], 'shampoo'),
  (['lotion'], 'lotion'),
  (['makeup'], 'makeup'),
];

const Map<String, String> _categoryTypes = {
  'Electronics': 'laptop',
  'Mobiles': 'smartphone',
  'Fashion': 'sneakers',
  'Home & Furniture': 'sofa',
  'Appliances': 'refrigerator',
  'Accessories': 'headphones',
  'Sports': 'dumbbells',
  'Beauty & Care': 'skincareSet',
};

const Map<String, List<String>> _typeImages = {
  'tv': ['u:1593359677879-a4bb92f829d1', 'u:1593784991095-a205069470b6'],
  'macbook': ['u:1517336714731-489689fd1ca8', 'u:1496181133206-80ce9b88a853'],
  'laptop': [
    'u:1496181133206-80ce9b88a853',
    'u:1593642632823-8f785ba67e45',
    'p:5083403',
    'p:7793104',
  ],
  'tablet': ['u:1544244015-0df4b3ffc6b0', 'p:1334598', 'p:8533227'],
  'console': ['u:1606813907291-d86efa9b94db'],
  'headphones': ['u:1505740420928-5e560c06d30e', 'u:1550009158-9ebf69173e03'],
  'airpods': ['p:3825517', 'p:3921845'],
  'earbuds': ['u:1590658268037-6bf12165a8df', 'u:1606220945770-b5b6c2c55bf1'],
  'speaker': ['u:1608043152269-423dbba4e7e1'],
  'camera': ['u:1526170375885-4d8ecf77b99f'],
  'iphone': [
    'u:1510557880182-3d4d3cba35a5',
    'u:1511707171634-5f897ff02aa9',
    'p:4792351',
  ],
  'galaxyPhone': [
    'u:1610945415295-d9bbf067e59c',
    'u:1598327105666-5b89351aff97',
  ],
  'redmi': ['u:1598327105666-5b89351aff97', 'u:1601784551446-20c9e07cdbdb'],
  'smartphone': [
    'u:1511707171634-5f897ff02aa9',
    'u:1580910051074-3eb694886505',
    'u:1565849904461-04a58ad377e0',
    'p:3850216',
  ],
  'sneakersNike': ['u:1542291026-7eec264c27ff', 'u:1549298916-b41d501d3772'],
  'sneakers': [
    'u:1491553895911-0055eca6402d',
    'p:1456706',
    'p:1580267',
    'u:1549298916-b41d501d3772',
  ],
  'denimJacket': ['p:16428589', 'p:11096066'],
  'jacket': ['u:1551028719-00167b16eac5', 'p:16428589'],
  'hoodie': ['u:1556821840-3a63f95609a7'],
  'jeans': ['u:1542272604-787c3835535d'],
  'dress': ['u:1595777457583-95e059d581b8'],
  'polo': ['u:1586363104862-3a5e2ab60d99'],
  'shirt': ['u:1521572163474-6864f9cf17ab'],
  'sofa': ['u:1555041469-a586c61ea9bc', 'u:1493663284031-b7e3aefcae8e'],
  'officeChair': ['p:31726674', 'p:13047847', 'u:1518455027359-f3f8164ba6bd'],
  'chair': ['u:1506439773649-6e0eb8cfb237', 'u:1567538096630-e0c55bd6374c'],
  'desk': ['u:1518455027359-f3f8164ba6bd', 'u:1519710164239-da123dc03ef4'],
  'diningTable': ['p:2092058', 'p:8763065'],
  'coffeeTable': ['p:7607460'],
  'tvStand': ['p:28195650', 'p:5710708'],
  'bed': ['u:1505693416388-ac5ce068fe85'],
  'wardrobe': ['u:1558997519-83ea9252edf8'],
  'bookshelf': ['u:1594620302200-9a762244a156'],
  'carpet': ['u:1600166898405-da9535204843'],
  'lamp': ['p:8263858', 'p:31726668'],
  'storageBoxes': ['p:8356210', 'p:2112638'],
  'washingMachine': ['u:1626806819282-2c1dc01a5e0c', 'p:4440652', 'p:5591836'],
  'refrigerator': ['u:1571175443880-49e1d25b2bc5', 'p:2343467', 'p:6631793'],
  'microwave': ['p:4686822', 'p:9462228'],
  'airFryer': ['p:35285814', 'p:29461935'],
  'airConditioner': ['p:38788452', 'p:6316054'],
  'dishwasher': ['u:1581622558663-b2e33377dfb2'],
  'standMixer': ['p:6996330', 'p:6996347'],
  'vacuum': ['p:9462133', 'u:1558317374-067fb5f30001'],
  'oven': ['p:8082207', 'p:19866416'],
  'blender': ['p:30946794'],
  'smartwatch': ['p:4041181', 'p:5081922', 'u:1523275335684-37898b6baf30'],
  'sunglasses': ['u:1572635196237-14b3f281503f'],
  'wallet': ['u:1627123424574-724758594e93'],
  'backpack': ['u:1553062407-98eeb64c6a62', 'u:1547949003-9792a18a2601'],
  'toteBag': ['p:9869067', 'p:8148587'],
  'makeupBag': ['p:3373739', 'p:21283032'],
  'handbag': ['u:1584917865442-de89df76afd3'],
  'mouse': ['u:1527864550417-7fd91fc51a46'],
  'powerBank': ['p:4526425'],
  'bike': ['u:1485965120184-e220f721d03e'],
  'treadmill': ['p:4959807', 'p:11175793', 'p:29149082'],
  'dumbbells': ['u:1638536532686-d610adfc8e5c'],
  'yogaMat': ['p:9325341', 'p:7592343'],
  'football': ['u:1614632537423-1e6c2e7e0aab'],
  'tennisRacket': ['p:5741292', 'p:7687912'],
  'boxingGloves': ['u:1549719386-74dfcbf7dbed'],
  'tent': ['u:1504280390367-361c6d9f38f4'],
  'basketball': ['u:1546519638-68e109498ffc'],
  'resistanceBands': ['p:4397831', 'p:6740822'],
  'perfume': ['u:1541643600914-78b084683601'],
  'lipstick': ['u:1586495777744-4413f21062fa'],
  'mascara': ['p:3373728', 'p:2688992'],
  'serum': ['u:1620916566398-39f1143ab7be', 'p:7796584', 'p:6767773'],
  'cream': ['u:1608571423902-eed4a5ad8108', 'u:1556228720-195a672e8a03'],
  'shampoo': ['u:1556228720-195a672e8a03', 'u:1571781926291-c477ebfd024b'],
  'lotion': ['u:1571781926291-c477ebfd024b', 'u:1608571423902-eed4a5ad8108'],
  'toothbrush': ['p:8823972', 'p:33384331'],
  'hairStraightener': ['p:3738339', 'p:3738359'],
  'hairDryer': ['p:7518761', 'p:7819725'],
  'epilator': ['p:16032298', 'p:19239092'],
  'skincareSet': [
    'p:6767773',
    'u:1620916566398-39f1143ab7be',
    'u:1571781926291-c477ebfd024b',
  ],
  'makeup': ['u:1596462502278-27bfdc403348', 'u:1512496015851-a90fb38ba796'],
};
