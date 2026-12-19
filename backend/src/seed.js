'use strict';

/**
 * Deterministic seed data for the ReCart Mart API.
 *
 * The core idea of ReCart Mart: every product has a CONDITION
 * (New / Used / Refurbished / Recycled) and a CATEGORY, and shoppers
 * filter by condition first, then category. The seed catalogue
 * guarantees at least 10 products for every condition x category
 * combination (4 x 8 = 32 combinations, 320 products), with stable
 * ids and prices - no randomness, so the catalogue is identical on
 * every server start. Prices are in EGP.
 */

const CONDITIONS = ['New', 'Used', 'Refurbished', 'Recycled'];

const CATEGORIES = [
  'Electronics',
  'Mobiles',
  'Fashion',
  'Home & Furniture',
  'Appliances',
  'Accessories',
  'Sports',
  'Beauty & Care',
];

const CONDITION_PRICE_FACTOR = {
  New: 1.0,
  Refurbished: 0.72,
  Used: 0.55,
  Recycled: 0.42,
};

const CONDITION_NOTES = {
  New: 'Brand new and sealed with official warranty.',
  Used: 'Used product in good condition. Photos show the actual item.',
  Refurbished:
    'Professionally refurbished, tested and certified with warranty.',
  Recycled: 'Made from recycled materials to reduce waste.',
};

/** Demo seller accounts. Password for every seeded account: demo1234 */
const SEED_SELLERS = [
  { id: 'seller-tech-store-egypt', name: 'Tech Store Egypt', email: 'techstore@recartmart.app' },
  { id: 'seller-nile-electronics', name: 'Nile Electronics', email: 'nile@recartmart.app' },
  { id: 'seller-recart-certified', name: 'Recart Certified', email: 'certified@recartmart.app' },
  { id: 'seller-eco-shop-cairo', name: 'Eco Shop Cairo', email: 'ecoshop@recartmart.app' },
  { id: 'seller-green-living-eg', name: 'Green Living EG', email: 'greenliving@recartmart.app' },
  { id: 'seller-ahmed-mohamed', name: 'Ahmed Mohamed', email: 'ahmed@recartmart.app' },
  { id: 'seller-sara-ali', name: 'Sara Ali', email: 'sara@recartmart.app' },
  { id: 'seller-omar-khaled', name: 'Omar Khaled', email: 'omar@recartmart.app' },
  { id: 'seller-mariam-hassan', name: 'Mariam Hassan', email: 'mariam@recartmart.app' },
  { id: 'seller-sport-zone', name: 'Sport Zone', email: 'sportzone@recartmart.app' },
  { id: 'seller-beauty-house', name: 'Beauty House', email: 'beautyhouse@recartmart.app' },
  { id: 'seller-cairo-deals', name: 'Cairo Deals', email: 'cairodeals@recartmart.app' },
];

/** Ten realistic products per category, with a typical new price in EGP. */
const CATALOGUE_POOLS = {
  Electronics: [
    ['Samsung 55 Inch Crystal UHD TV', 27999],
    ['LG 43 Inch Smart TV', 17499],
    ['MacBook Air M2 256GB', 54999],
    ['Dell Inspiron 15 Laptop', 28999],
    ['Lenovo IdeaPad Slim 3', 21999],
    ['HP Pavilion Gaming Laptop', 38999],
    ['Sony Bravia 50 Inch TV', 31999],
    ['Apple iPad 10th Generation', 23499],
    ['Samsung Galaxy Tab A9', 11999],
    ['PlayStation 5 Console', 32999],
  ],
  Mobiles: [
    ['iPhone 13 128GB', 31499],
    ['iPhone 14 128GB', 36499],
    ['iPhone 15 128GB', 42499],
    ['Samsung Galaxy S23', 33999],
    ['Samsung Galaxy A35 5G', 14499],
    ['Xiaomi Redmi Note 13', 9499],
    ['Oppo Reno 11', 16999],
    ['Realme 12 Pro', 13999],
    ['Vivo V30', 18499],
    ['Honor X9b', 12999],
  ],
  Fashion: [
    ['Nike Air Max Sneakers', 6499],
    ['Adidas Ultraboost Shoes', 7299],
    ['Zara Denim Jacket', 2899],
    ['H&M Cotton Hoodie', 1499],
    ["Levi's 501 Jeans", 3499],
    ['Puma Running Shoes', 4299],
    ['Tommy Hilfiger Polo Shirt', 2799],
    ['Mango Summer Dress', 2199],
    ['Skechers Go Walk Shoes', 3899],
    ['Converse Chuck Taylor', 2999],
  ],
  'Home & Furniture': [
    ['IKEA Malm Bed Frame', 12499],
    ['Wooden Dining Table 6 Chairs', 18999],
    ['Fabric Sofa 3-Seater', 22999],
    ['Bookshelf 5-Tier', 4499],
    ['Home Office Desk', 5999],
    ['Ergonomic Office Chair', 5499],
    ['Wardrobe 2-Door', 13999],
    ['Marble Coffee Table', 4799],
    ['TV Stand Unit', 6499],
    ['Carpet 160x230 cm', 3899],
  ],
  Appliances: [
    ['Samsung Washing Machine 9kg', 28499],
    ['LG Refrigerator 450L', 42999],
    ['Sharp Microwave 25L', 6499],
    ['Philips Air Fryer XL', 6499],
    ['Tornado Air Conditioner 1.5HP', 32499],
    ['Bosch Dishwasher', 36499],
    ['Kenwood Kitchen Machine', 11999],
    ['Panasonic Vacuum Cleaner', 7499],
    ['Fresh Electric Oven 65L', 13499],
    ['Braun Blender 1000W', 4299],
  ],
  Accessories: [
    ['AirPods Pro 2nd Generation', 10999],
    ['Sony WH-1000XM4 Headphones', 13499],
    ['Apple Watch SE', 13499],
    ['Samsung Galaxy Watch 6', 11999],
    ['Anker Power Bank 20000mAh', 1499],
    ['JBL Tune Wireless Headphones', 3499],
    ['Ray-Ban Aviator Sunglasses', 5499],
    ['Genuine Leather Wallet', 899],
    ['Laptop Backpack Anti-Theft', 1299],
    ['Logitech Wireless Mouse', 999],
  ],
  Sports: [
    ['Mountain Bike 27.5 Inch', 14999],
    ['Electric Treadmill', 28999],
    ['Adjustable Dumbbells 24kg', 4499],
    ['Yoga Mat Pro 6mm', 749],
    ['Adidas Football Size 5', 1299],
    ['Wilson Tennis Racket', 5499],
    ['Everlast Boxing Gloves', 1799],
    ['Camping Tent 4-Person', 6499],
    ['Resistance Bands Set', 599],
    ['Spalding Basketball', 1499],
  ],
  'Beauty & Care': [
    ['CeraVe Moisturising Cream', 649],
    ['The Ordinary Niacinamide Serum', 549],
    ['Philips Hair Dryer', 1899],
    ['Braun Silk-epil Epilator', 4499],
    ["L'Oreal Shampoo and Conditioner Set", 449],
    ['Nivea Body Lotion 400ml', 279],
    ['Maybelline Lash Sensational Mascara', 399],
    ['MAC Matte Lipstick', 949],
    ['Oral-B Electric Toothbrush', 2499],
    ['Hugo Boss Perfume 100ml', 3999],
  ],
};

function descriptionFor(name, condition, category) {
  switch (condition) {
    case 'New':
      return `Brand new ${name}, sealed in its original packaging with official warranty. A great pick in ${category}.`;
    case 'Refurbished':
      return `Refurbished ${name}, professionally repaired, cleaned and fully tested by Recart Certified technicians. Works like new for a much lower price.`;
    case 'Recycled':
      return `Eco-friendly ${name} made with recycled and upcycled materials. Same quality, less waste for the planet.`;
    case 'Used':
    default:
      return `Used ${name} in good working condition, sold by a verified Recart Mart seller. A smart way to save money in ${category}.`;
  }
}

function roundPrice(value) {
  const rounded = Math.round(value / 100) * 100 - 1;
  return rounded < 99 ? 99 : rounded;
}

function slugify(text) {
  return text
    .toLowerCase()
    .replace(/&/g, 'and')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
}

/** 320 seed products: 10 per condition x category, stable ids. */
function seedProducts() {
  const products = [];
  let index = 0;

  for (const category of CATEGORIES) {
    const pool = CATALOGUE_POOLS[category];
    for (const condition of CONDITIONS) {
      pool.forEach(([name, basePrice], i) => {
        const factor = CONDITION_PRICE_FACTOR[condition];
        // Small deterministic variation so prices do not look cloned.
        const variation = 1 + (((index * 7) % 5) - 2) * 0.03;
        const price = roundPrice(basePrice * factor * variation);
        const discount = 12 + ((index * 11) % 28); // 12% - 39%
        const oldPrice = roundPrice(price / (1 - discount / 100));
        const seller = SEED_SELLERS[index % SEED_SELLERS.length];

        products.push({
          id: `seed-${slugify(category)}-${condition.toLowerCase()}-${i + 1}`,
          name:
            condition === 'Recycled' &&
            !name.toLowerCase().includes('recycled')
              ? `Recycled ${name}`
              : name,
          condition,
          category,
          price,
          oldPrice: oldPrice > price ? oldPrice : price + 100,
          currency: 'EGP',
          rating: Number((4.3 + ((index * 37) % 7) / 10).toFixed(1)),
          reviews: 40 + ((index * 53) % 900),
          description: descriptionFor(name, condition, category),
          conditionNote: CONDITION_NOTES[condition],
          sellerId: seller.id,
          sellerName: seller.name,
          sellerRating: Number((4.5 + ((index * 29) % 5) / 10).toFixed(1)),
          sellerSales: 60 + ((index * 97) % 2400),
          createdAt: '2026-12-19T00:00:00.000Z',
        });
        index += 1;
      });
    }
  }
  return products;
}

module.exports = {
  CONDITIONS,
  CATEGORIES,
  CONDITION_NOTES,
  SEED_SELLERS,
  seedProducts,
  slugify,
};
