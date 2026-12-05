class ShopItem {
  const ShopItem({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.maxStock,
  });

  final int id;
  final String name;
  final String category;
  final String? description;
  final int price;
  final String imageUrl;
  final int maxStock;

  factory ShopItem.fromJson(Map<String, dynamic> json) {
    return ShopItem(
      id: _intValue(json, 'id'),
      name: _stringValue(json, 'name'),
      category: _stringValue(json, 'category'),
      description: json['description'] as String?,
      price: _intValue(json, 'price'),
      imageUrl: _stringValue(json, 'image_url'),
      maxStock: _nonNegativeInt(json, 'max_stock'),
    );
  }
}

class CartLine {
  const CartLine({
    required this.itemId,
    required this.name,
    required this.category,
    required this.imageUrl,
    required this.isActive,
    required this.maxStock,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
  });

  final int itemId;
  final String name;
  final String category;
  final String imageUrl;
  final bool isActive;
  final int maxStock;
  final int unitPrice;
  final int quantity;
  final int subtotal;

  factory CartLine.fromJson(Map<String, dynamic> json) {
    return CartLine(
      itemId: _intValue(json, 'item_id'),
      name: _stringValue(json, 'name'),
      category: _stringValue(json, 'category'),
      imageUrl: _stringValue(json, 'image_url'),
      isActive: json['is_active'] == true,
      maxStock: _nonNegativeInt(json, 'max_stock'),
      unitPrice: _intValue(json, 'unit_price'),
      quantity: _intValue(json, 'quantity'),
      subtotal: _intValue(json, 'subtotal'),
    );
  }
}

class Cart {
  const Cart({required this.id, required this.items, required this.subtotal});

  const Cart.empty() : id = null, items = const [], subtotal = 0;

  final int? id;
  final List<CartLine> items;
  final int subtotal;

  int get itemCount => items.fold(0, (total, line) => total + line.quantity);

  factory Cart.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    if (items is! List) {
      throw const FormatException('The cart items are invalid.');
    }

    return Cart(
      id: json['id'] == null ? null : _intValue(json, 'id'),
      items: items.map((item) => CartLine.fromJson(_mapValue(item))).toList(),
      subtotal: _intValue(json, 'subtotal'),
    );
  }
}

class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.name,
    required this.accountName,
    required this.accountNumber,
    required this.instructions,
  });

  final int id;
  final String name;
  final String accountName;
  final String accountNumber;
  final String instructions;

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: _intValue(json, 'id'),
      name: _stringValue(json, 'name'),
      accountName: _stringValue(json, 'account_name'),
      accountNumber: _stringValue(json, 'account_number'),
      instructions: _stringValue(json, 'instructions'),
    );
  }
}

class OrderLine {
  const OrderLine({
    required this.name,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
  });

  final String name;
  final int unitPrice;
  final int quantity;
  final int subtotal;

  factory OrderLine.fromJson(Map<String, dynamic> json) {
    return OrderLine(
      name: _stringValue(json, 'item_name'),
      unitPrice: _intValue(json, 'unit_price'),
      quantity: _intValue(json, 'quantity'),
      subtotal: _intValue(json, 'subtotal'),
    );
  }
}

class OrderPayment {
  const OrderPayment({
    required this.id,
    required this.amount,
    required this.status,
    required this.rejectionReason,
    required this.slipUrl,
  });

  final int id;
  final int amount;
  final String status;
  final String? rejectionReason;
  final String? slipUrl;

  factory OrderPayment.fromJson(Map<String, dynamic> json) {
    return OrderPayment(
      id: _intValue(json, 'id'),
      amount: _intValue(json, 'amount'),
      status: _stringValue(json, 'status'),
      rejectionReason: json['rejection_reason'] as String?,
      slipUrl: json['slip_url'] as String?,
    );
  }
}

class ShopOrder {
  const ShopOrder({
    required this.id,
    required this.orderNumber,
    required this.deliveryName,
    required this.phone,
    required this.address,
    required this.township,
    required this.subtotal,
    required this.totalAmount,
    required this.status,
    required this.rejectionReason,
    required this.createdAt,
    required this.items,
    required this.payments,
  });

  final int id;
  final String orderNumber;
  final String deliveryName;
  final String phone;
  final String address;
  final String township;
  final int subtotal;
  final int totalAmount;
  final String status;
  final String? rejectionReason;
  final DateTime? createdAt;
  final List<OrderLine> items;
  final List<OrderPayment> payments;

  bool get canCancel =>
      status == 'pending_payment' || status == 'payment_submitted';

  bool get canResubmitPayment => status == 'payment_rejected';

  String get statusLabel => switch (status) {
    'pending_payment' => 'Ordered',
    'payment_submitted' => 'Payment Submitted',
    'payment_approved' => 'Payment Approved',
    'payment_rejected' => 'Payment Rejected',
    'processing' => 'Processing',
    'delivered' => 'Delivered',
    'cancelled' => 'Cancelled',
    _ => status,
  };

  factory ShopOrder.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final rawPayments = json['payments'];
    if (rawItems != null && rawItems is! List ||
        rawPayments != null && rawPayments is! List) {
      throw const FormatException('The order details are invalid.');
    }

    return ShopOrder(
      id: _intValue(json, 'id'),
      orderNumber: _stringValue(json, 'order_number'),
      deliveryName: _stringValue(json, 'delivery_name'),
      phone: _stringValue(json, 'phone'),
      address: _stringValue(json, 'address'),
      township: _stringValue(json, 'township'),
      subtotal: _intValue(json, 'subtotal'),
      totalAmount: _intValue(json, 'total_amount'),
      status: _stringValue(json, 'status'),
      rejectionReason: json['rejection_reason'] as String?,
      createdAt: DateTime.tryParse('${json['created_at'] ?? ''}'),
      items: (rawItems as List? ?? const [])
          .map((item) => OrderLine.fromJson(_mapValue(item)))
          .toList(),
      payments: (rawPayments as List? ?? const [])
          .map((payment) => OrderPayment.fromJson(_mapValue(payment)))
          .toList(),
    );
  }
}

class OrdersPage {
  const OrdersPage({
    required this.orders,
    required this.currentPage,
    required this.lastPage,
  });

  final List<ShopOrder> orders;
  final int currentPage;
  final int lastPage;

  bool get hasNextPage => currentPage < lastPage;
}

Map<String, dynamic> _mapValue(Object? value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }
  throw const FormatException('The server returned an invalid record.');
}

String _stringValue(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String) {
    return value;
  }
  throw FormatException('The server record is missing $key.');
}

int _intValue(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is int) {
    return value;
  }
  if (value is num && value.isFinite && value == value.roundToDouble()) {
    return value.toInt();
  }
  throw FormatException('The server record has an invalid $key.');
}

int _nonNegativeInt(Map<String, dynamic> json, String key) {
  final value = _intValue(json, key);
  if (value < 0) {
    throw FormatException('The server record has an invalid $key.');
  }
  return value;
}
