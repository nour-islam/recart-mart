'use strict';

const { CONDITIONS, CATEGORIES } = require('./seed');

/** OpenAPI 3.0 description of the ReCart Mart API (served at /openapi.json). */

const productSchema = {
  type: 'object',
  properties: {
    id: { type: 'string', example: 'seed-electronics-used-1' },
    name: { type: 'string', example: 'Samsung 55 Inch Crystal UHD TV' },
    condition: { type: 'string', enum: CONDITIONS, example: 'Used' },
    category: { type: 'string', enum: CATEGORIES, example: 'Electronics' },
    price: { type: 'integer', example: 15399, description: 'Price in EGP' },
    oldPrice: { type: 'integer', example: 19999 },
    discountPercent: { type: 'integer', example: 23 },
    currency: { type: 'string', example: 'EGP' },
    rating: { type: 'number', example: 4.6 },
    reviews: { type: 'integer', example: 312 },
    description: { type: 'string' },
    conditionNote: { type: 'string' },
    sellerId: { type: 'string', example: 'seller-nile-electronics' },
    sellerName: { type: 'string', example: 'Nile Electronics' },
    sellerRating: { type: 'number', example: 4.8 },
    sellerSales: { type: 'integer', example: 2310 },
    createdAt: { type: 'string', format: 'date-time' },
  },
};

const errorResponse = {
  description: 'Error',
  content: {
    'application/json': {
      schema: {
        type: 'object',
        properties: {
          success: { type: 'boolean', example: false },
          error: {
            type: 'object',
            properties: {
              code: { type: 'string', example: 'VALIDATION_ERROR' },
              message: { type: 'string' },
            },
          },
        },
      },
    },
  },
};

function jsonResponse(description, schema) {
  return {
    description,
    content: { 'application/json': { schema } },
  };
}

function successSchema(dataSchema) {
  return {
    type: 'object',
    properties: {
      success: { type: 'boolean', example: true },
      data: dataSchema,
    },
  };
}

const authResponse = successSchema({
  type: 'object',
  properties: {
    user: { $ref: '#/components/schemas/User' },
    token: { type: 'string', description: 'JWT - send as Bearer token' },
  },
});

const openapi = {
  openapi: '3.0.3',
  info: {
    title: 'ReCart Mart API',
    version: '1.0.0',
    description:
      'REST API for ReCart Mart, the marketplace where you shop by product ' +
      'condition first (New / Used / Refurbished / Recycled), then category. ' +
      'Buy • Sell • Recycle. Prices are in EGP. ' +
      'Demo account: demo@recartmart.app / demo1234.',
  },
  servers: [{ url: '/', description: 'This server' }],
  tags: [
    { name: 'Meta' },
    { name: 'Auth' },
    { name: 'Products' },
    { name: 'Sellers' },
    { name: 'Wishlist' },
    { name: 'Cart' },
    { name: 'Orders' },
  ],
  components: {
    securitySchemes: {
      bearerAuth: { type: 'http', scheme: 'bearer', bearerFormat: 'JWT' },
    },
    schemas: {
      User: {
        type: 'object',
        properties: {
          id: { type: 'string' },
          name: { type: 'string' },
          email: { type: 'string', format: 'email' },
          role: { type: 'string', enum: ['buyer', 'seller'] },
          createdAt: { type: 'string', format: 'date-time' },
        },
      },
      Product: productSchema,
      Cart: {
        type: 'object',
        properties: {
          items: {
            type: 'array',
            items: {
              type: 'object',
              properties: {
                product: productSchema,
                quantity: { type: 'integer' },
                lineTotal: { type: 'integer' },
              },
            },
          },
          itemCount: { type: 'integer' },
          subtotal: { type: 'integer' },
          deliveryFee: {
            type: 'integer',
            description: 'Free for subtotal >= EGP 5000, otherwise EGP 60',
          },
          total: { type: 'integer' },
          currency: { type: 'string', example: 'EGP' },
        },
      },
      Order: {
        type: 'object',
        properties: {
          id: { type: 'string' },
          orderNumber: { type: 'string', example: 'RCM-1001' },
          items: { type: 'array', items: { type: 'object' } },
          subtotal: { type: 'integer' },
          deliveryFee: { type: 'integer' },
          total: { type: 'integer' },
          currency: { type: 'string', example: 'EGP' },
          paymentMethod: {
            type: 'string',
            enum: ['Cash on Delivery', 'Card'],
          },
          status: { type: 'string', example: 'Placed' },
          createdAt: { type: 'string', format: 'date-time' },
        },
      },
    },
  },
  paths: {
    '/health': {
      get: {
        tags: ['Meta'],
        summary: 'Health check',
        responses: {
          200: jsonResponse(
            'Server is up',
            successSchema({
              type: 'object',
              properties: {
                status: { type: 'string', example: 'ok' },
                service: { type: 'string', example: 'recart-mart-api' },
                products: { type: 'integer', example: 320 },
              },
            }),
          ),
        },
      },
    },
    '/categories': {
      get: {
        tags: ['Meta'],
        summary: 'List categories with product counts',
        responses: { 200: jsonResponse('Categories', successSchema({ type: 'object' })) },
      },
    },
    '/conditions': {
      get: {
        tags: ['Meta'],
        summary: 'List conditions (New/Used/Refurbished/Recycled) with counts',
        responses: { 200: jsonResponse('Conditions', successSchema({ type: 'object' })) },
      },
    },
    '/auth/register': {
      post: {
        tags: ['Auth'],
        summary: 'Register a new account',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['name', 'email', 'password'],
                properties: {
                  name: { type: 'string', example: 'Nour Islam' },
                  email: { type: 'string', example: 'nour@example.com' },
                  password: { type: 'string', example: 'secret123' },
                },
              },
            },
          },
        },
        responses: {
          201: jsonResponse('Registered', authResponse),
          400: errorResponse,
          409: errorResponse,
        },
      },
    },
    '/auth/login': {
      post: {
        tags: ['Auth'],
        summary: 'Login and receive a JWT',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['email', 'password'],
                properties: {
                  email: { type: 'string', example: 'demo@recartmart.app' },
                  password: { type: 'string', example: 'demo1234' },
                },
              },
            },
          },
        },
        responses: {
          200: jsonResponse('Logged in', authResponse),
          401: errorResponse,
        },
      },
    },
    '/auth/me': {
      get: {
        tags: ['Auth'],
        summary: 'Current user',
        security: [{ bearerAuth: [] }],
        responses: {
          200: jsonResponse(
            'Current user',
            successSchema({
              type: 'object',
              properties: { user: { $ref: '#/components/schemas/User' } },
            }),
          ),
          401: errorResponse,
        },
      },
    },
    '/products': {
      get: {
        tags: ['Products'],
        summary: 'List products - filter by condition first, then category',
        parameters: [
          { name: 'condition', in: 'query', schema: { type: 'string', enum: CONDITIONS } },
          { name: 'category', in: 'query', schema: { type: 'string', enum: CATEGORIES } },
          { name: 'search', in: 'query', schema: { type: 'string' } },
          { name: 'seller', in: 'query', schema: { type: 'string' }, description: 'Seller name contains' },
          { name: 'sellerId', in: 'query', schema: { type: 'string' } },
          { name: 'minPrice', in: 'query', schema: { type: 'number' } },
          { name: 'maxPrice', in: 'query', schema: { type: 'number' } },
          {
            name: 'sort',
            in: 'query',
            schema: {
              type: 'string',
              enum: ['newest', 'price_asc', 'price_desc', 'rating', 'popular'],
            },
          },
          { name: 'page', in: 'query', schema: { type: 'integer', default: 1 } },
          { name: 'limit', in: 'query', schema: { type: 'integer', default: 20, maximum: 100 } },
        ],
        responses: {
          200: jsonResponse(
            'Paginated products',
            successSchema({
              type: 'object',
              properties: {
                items: { type: 'array', items: productSchema },
                pagination: { type: 'object' },
              },
            }),
          ),
          400: errorResponse,
        },
      },
      post: {
        tags: ['Products'],
        summary: 'Publish a product (seller = current user)',
        security: [{ bearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['name', 'condition', 'category', 'price'],
                properties: {
                  name: { type: 'string', example: 'Used iPhone 12 128GB' },
                  condition: { type: 'string', enum: CONDITIONS },
                  category: { type: 'string', enum: CATEGORIES },
                  price: { type: 'integer', example: 14999 },
                  oldPrice: { type: 'integer', example: 18999 },
                  description: { type: 'string' },
                  conditionNote: { type: 'string' },
                },
              },
            },
          },
        },
        responses: {
          201: jsonResponse('Created', successSchema({ type: 'object' })),
          400: errorResponse,
          401: errorResponse,
        },
      },
    },
    '/products/{id}': {
      get: {
        tags: ['Products'],
        summary: 'Product details',
        parameters: [
          { name: 'id', in: 'path', required: true, schema: { type: 'string' } },
        ],
        responses: {
          200: jsonResponse('Product', successSchema({ type: 'object' })),
          404: errorResponse,
        },
      },
      put: {
        tags: ['Products'],
        summary: 'Update my product (owner only)',
        security: [{ bearerAuth: [] }],
        parameters: [
          { name: 'id', in: 'path', required: true, schema: { type: 'string' } },
        ],
        responses: {
          200: jsonResponse('Updated', successSchema({ type: 'object' })),
          400: errorResponse,
          401: errorResponse,
          403: errorResponse,
          404: errorResponse,
        },
      },
      delete: {
        tags: ['Products'],
        summary: 'Delete my product (owner only)',
        security: [{ bearerAuth: [] }],
        parameters: [
          { name: 'id', in: 'path', required: true, schema: { type: 'string' } },
        ],
        responses: {
          200: jsonResponse('Deleted', successSchema({ type: 'object' })),
          401: errorResponse,
          403: errorResponse,
          404: errorResponse,
        },
      },
    },
    '/sellers': {
      get: {
        tags: ['Sellers'],
        summary: 'List sellers',
        responses: { 200: jsonResponse('Sellers', successSchema({ type: 'object' })) },
      },
    },
    '/sellers/{id}': {
      get: {
        tags: ['Sellers'],
        summary: 'Seller profile',
        parameters: [
          { name: 'id', in: 'path', required: true, schema: { type: 'string' } },
        ],
        responses: {
          200: jsonResponse('Seller', successSchema({ type: 'object' })),
          404: errorResponse,
        },
      },
    },
    '/sellers/{id}/products': {
      get: {
        tags: ['Sellers'],
        summary: "Seller's products",
        parameters: [
          { name: 'id', in: 'path', required: true, schema: { type: 'string' } },
          { name: 'page', in: 'query', schema: { type: 'integer' } },
          { name: 'limit', in: 'query', schema: { type: 'integer' } },
        ],
        responses: {
          200: jsonResponse('Products', successSchema({ type: 'object' })),
          404: errorResponse,
        },
      },
    },
    '/wishlist': {
      get: {
        tags: ['Wishlist'],
        summary: 'My wishlist',
        security: [{ bearerAuth: [] }],
        responses: { 200: jsonResponse('Wishlist', successSchema({ type: 'object' })) },
      },
      post: {
        tags: ['Wishlist'],
        summary: 'Add a product to my wishlist',
        security: [{ bearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['productId'],
                properties: { productId: { type: 'string' } },
              },
            },
          },
        },
        responses: {
          201: jsonResponse('Added', successSchema({ type: 'object' })),
          404: errorResponse,
        },
      },
    },
    '/wishlist/{productId}': {
      delete: {
        tags: ['Wishlist'],
        summary: 'Remove a product from my wishlist',
        security: [{ bearerAuth: [] }],
        parameters: [
          { name: 'productId', in: 'path', required: true, schema: { type: 'string' } },
        ],
        responses: { 200: jsonResponse('Removed', successSchema({ type: 'object' })) },
      },
    },
    '/cart': {
      get: {
        tags: ['Cart'],
        summary: 'My cart with totals (free delivery >= EGP 5000)',
        security: [{ bearerAuth: [] }],
        responses: {
          200: jsonResponse(
            'Cart',
            successSchema({
              type: 'object',
              properties: { cart: { $ref: '#/components/schemas/Cart' } },
            }),
          ),
        },
      },
      post: {
        tags: ['Cart'],
        summary: 'Add an item to my cart',
        security: [{ bearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['productId'],
                properties: {
                  productId: { type: 'string' },
                  quantity: { type: 'integer', default: 1 },
                },
              },
            },
          },
        },
        responses: {
          201: jsonResponse('Added', successSchema({ type: 'object' })),
          400: errorResponse,
          404: errorResponse,
        },
      },
      delete: {
        tags: ['Cart'],
        summary: 'Clear my cart',
        security: [{ bearerAuth: [] }],
        responses: { 200: jsonResponse('Cleared', successSchema({ type: 'object' })) },
      },
    },
    '/cart/{productId}': {
      put: {
        tags: ['Cart'],
        summary: 'Set item quantity',
        security: [{ bearerAuth: [] }],
        parameters: [
          { name: 'productId', in: 'path', required: true, schema: { type: 'string' } },
        ],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['quantity'],
                properties: { quantity: { type: 'integer' } },
              },
            },
          },
        },
        responses: {
          200: jsonResponse('Updated', successSchema({ type: 'object' })),
          404: errorResponse,
        },
      },
      delete: {
        tags: ['Cart'],
        summary: 'Remove an item from my cart',
        security: [{ bearerAuth: [] }],
        parameters: [
          { name: 'productId', in: 'path', required: true, schema: { type: 'string' } },
        ],
        responses: { 200: jsonResponse('Removed', successSchema({ type: 'object' })) },
      },
    },
    '/orders': {
      post: {
        tags: ['Orders'],
        summary: 'Checkout - turn my cart into an order (clears the cart)',
        security: [{ bearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['name', 'phone', 'address', 'city'],
                properties: {
                  name: { type: 'string', example: 'Nour Islam' },
                  phone: { type: 'string', example: '01001234567' },
                  email: { type: 'string', example: 'nour@example.com' },
                  address: { type: 'string', example: '12 Nile Street' },
                  city: { type: 'string', example: 'Cairo' },
                  paymentMethod: {
                    type: 'string',
                    enum: ['Cash on Delivery', 'Card'],
                    default: 'Cash on Delivery',
                  },
                },
              },
            },
          },
        },
        responses: {
          201: jsonResponse(
            'Order placed',
            successSchema({
              type: 'object',
              properties: { order: { $ref: '#/components/schemas/Order' } },
            }),
          ),
          400: errorResponse,
        },
      },
      get: {
        tags: ['Orders'],
        summary: 'My orders, newest first',
        security: [{ bearerAuth: [] }],
        responses: { 200: jsonResponse('Orders', successSchema({ type: 'object' })) },
      },
    },
    '/orders/{id}': {
      get: {
        tags: ['Orders'],
        summary: 'One of my orders',
        security: [{ bearerAuth: [] }],
        parameters: [
          { name: 'id', in: 'path', required: true, schema: { type: 'string' } },
        ],
        responses: {
          200: jsonResponse('Order', successSchema({ type: 'object' })),
          404: errorResponse,
        },
      },
    },
  },
};

module.exports = { openapi };
