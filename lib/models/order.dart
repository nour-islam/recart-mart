class OrderItem {
  final String productId;
  final String name;
  final int price;
  final int quantity;

  const OrderItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
  });

  int get total => price * quantity;

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'name': name,
      'price': price,
      'quantity': quantity,
    };
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['productId'] as String? ?? '',
      name: json['name'] as String? ?? 'Product',
      price: (json['price'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}

class Order {
  final String id;
  final DateTime date;
  final List<OrderItem> items;
  final int subtotal;

  /// Promo-code discount subtracted from the subtotal (0 = none).
  final int discount;

  /// Promo code used, e.g. RECART10 / GREEN15 (null = none).
  final String? couponCode;
  final int deliveryFee;
  final int total;
  final String paymentMethod;
  final String customerName;
  final String phone;
  final String address;
  final String city;
  final String status;
  final String paymentStatus;
  final String? paymentReference;

  const Order({
    required this.id,
    required this.date,
    required this.items,
    required this.subtotal,
    this.discount = 0,
    this.couponCode,
    required this.deliveryFee,
    required this.total,
    required this.paymentMethod,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.city,
    this.status = 'Processing',
    this.paymentStatus = 'Unpaid',
    this.paymentReference,
  });

  Order copyWith({
    String? status,
    String? paymentStatus,
    String? paymentReference,
  }) {
    return Order(
      id: id,
      date: date,
      items: items,
      subtotal: subtotal,
      discount: discount,
      couponCode: couponCode,
      deliveryFee: deliveryFee,
      total: total,
      paymentMethod: paymentMethod,
      customerName: customerName,
      phone: phone,
      address: address,
      city: city,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentReference: paymentReference ?? this.paymentReference,
    );
  }

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'discount': discount,
      'couponCode': couponCode,
      'deliveryFee': deliveryFee,
      'total': total,
      'paymentMethod': paymentMethod,
      'customerName': customerName,
      'phone': phone,
      'address': address,
      'city': city,
      'status': status,
      'paymentStatus': paymentStatus,
      'paymentReference': paymentReference,
    };
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? <dynamic>[];
    return Order(
      id: json['id'] as String? ?? '',
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      items:
          rawItems
              .map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
              .toList(),
      subtotal: (json['subtotal'] as num?)?.toInt() ?? 0,
      // Orders saved before promo codes existed have no discount.
      discount: (json['discount'] as num?)?.toInt() ?? 0,
      couponCode: json['couponCode'] as String?,
      deliveryFee: (json['deliveryFee'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      paymentMethod: json['paymentMethod'] as String? ?? 'Cash on Delivery',
      customerName: json['customerName'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      status: json['status'] as String? ?? 'Processing',
      paymentStatus: json['paymentStatus'] as String? ?? 'Unpaid',
      paymentReference: json['paymentReference'] as String?,
    );
  }
}
