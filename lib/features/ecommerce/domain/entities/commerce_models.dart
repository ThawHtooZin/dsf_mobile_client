class ShopItem {
  const ShopItem({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.maxStock,
    this.thumbnailUrl,
    this.zoomUrl,
    this.categoryId,
    this.categoryNameMm,
    this.optionGroups = const {},
    this.variants = const [],
  });

  final int id;
  final String name;
  final String category;
  final String? description;
  final int price;
  final String imageUrl;
  final String? thumbnailUrl;
  final String? zoomUrl;
  final int maxStock;
  final int? categoryId;
  final String? categoryNameMm;
  final Map<String, Map<String, String?>> optionGroups;
  final List<ShopVariant> variants;

  ShopImage get image => ShopImage(
    displayUrl: imageUrl,
    thumbnailUrl: thumbnailUrl,
    zoomUrl: zoomUrl,
  );

  factory ShopItem.fromJson(Map<String, dynamic> json) {
    return ShopItem(
      id: _intValue(json, 'id'),
      name: _stringValue(json, 'name'),
      category: _stringValue(json, 'category'),
      description: json['description'] as String?,
      price: _intValue(json, 'price'),
      imageUrl: _stringValue(json, 'image_url'),
      thumbnailUrl: json['thumbnail_url'] as String?,
      zoomUrl: json['zoom_url'] as String?,
      maxStock: _nonNegativeInt(json, 'max_stock'),
      categoryId: _optionalInt(json['category_id']),
      categoryNameMm: json['category_name_mm'] as String?,
      optionGroups: _optionGroups(json['options']),
      variants: _records(json['variants']).map(ShopVariant.fromJson).toList(),
    );
  }
}

class ShopImage {
  const ShopImage({required this.displayUrl, this.thumbnailUrl, this.zoomUrl});

  final String displayUrl;
  final String? thumbnailUrl;
  final String? zoomUrl;

  String get thumbnail =>
      thumbnailUrl?.isNotEmpty == true ? thumbnailUrl! : displayUrl;

  String get zoom => zoomUrl?.isNotEmpty == true ? zoomUrl! : displayUrl;

  factory ShopImage.fromJson(Map<String, dynamic> json) => ShopImage(
    displayUrl: _stringValue(json, 'image_url'),
    thumbnailUrl: json['thumbnail_url'] as String?,
    zoomUrl: json['zoom_url'] as String?,
  );
}

class ShopVariant {
  const ShopVariant({
    required this.id,
    required this.optionValues,
    required this.price,
    required this.stock,
    required this.isActive,
    required this.isDefault,
    required this.images,
    this.imageDetails = const [],
    this.buttonImages = const {},
  });

  final int id;
  final Map<String, String> optionValues;
  final int price;
  final int stock;
  final bool isActive;
  final bool isDefault;
  final List<String> images;
  final List<ShopImage> imageDetails;
  final Map<String, String> buttonImages;

  bool get purchasable => isActive && stock > 0;

  ShopImage imageAt(int index) => index < imageDetails.length
      ? imageDetails[index]
      : ShopImage(displayUrl: images[index]);

  factory ShopVariant.fromJson(Map<String, dynamic> json) {
    final images = _records(json['images']).map(ShopImage.fromJson).toList();
    return ShopVariant(
      id: _intValue(json, 'id'),
      optionValues: _stringMap(json['option_values']),
      price: _nonNegativeInt(json, 'price'),
      stock: _nonNegativeInt(json, 'stock_quantity'),
      isActive: json['is_active'] == true,
      isDefault: json['is_default'] == true,
      images: images.map((image) => image.displayUrl).toList(),
      imageDetails: images,
      buttonImages: _stringMap(json['button_images']),
    );
  }
}

class ShopCategory {
  const ShopCategory({
    required this.id,
    required this.name,
    this.nameMm,
    this.imageUrl,
  });

  final int id;
  final String name;
  final String? nameMm;
  final String? imageUrl;

  factory ShopCategory.fromJson(Map<String, dynamic> json) => ShopCategory(
    id: _intValue(json, 'id'),
    name: _stringValue(json, 'name'),
    nameMm: json['name_mm'] as String?,
    imageUrl: json['image_url'] as String?,
  );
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
    this.cartItemId,
    this.variantId,
    this.optionValues = const {},
    this.categoryNameMm,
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
  final int? cartItemId;
  final int? variantId;
  final Map<String, String> optionValues;
  final String? categoryNameMm;
  int get lineId => cartItemId ?? itemId;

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
      cartItemId: _optionalInt(json['cart_item_id']),
      variantId: _optionalInt(json['variant_id']),
      optionValues: _stringMap(json['option_values']),
      categoryNameMm: json['category_name_mm'] as String?,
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
    final accountNumber = json['account_number'];
    final instructions = json['instructions'];
    return PaymentMethod(
      id: _intValue(json, 'id'),
      name: _stringValue(json, 'name'),
      accountName: _stringValue(json, 'account_name'),
      accountNumber: accountNumber is String && accountNumber.trim().isNotEmpty
          ? accountNumber
          : _stringValue(json, 'phone_number'),
      instructions: instructions is String ? instructions : '',
    );
  }
}

class OrderLine {
  const OrderLine({
    required this.name,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
    this.optionValues = const {},
    this.variantId,
  });

  final String name;
  final int unitPrice;
  final int quantity;
  final int subtotal;
  final Map<String, String> optionValues;
  final int? variantId;

  factory OrderLine.fromJson(Map<String, dynamic> json) {
    return OrderLine(
      name: _stringValue(json, 'item_name'),
      unitPrice: _intValue(json, 'unit_price'),
      quantity: _intValue(json, 'quantity'),
      subtotal: _intValue(json, 'subtotal'),
      optionValues: _stringMap(json['option_values']),
      variantId: _optionalInt(json['variant_id']),
    );
  }
}

int? _optionalInt(Object? value) =>
    value is num && value.isFinite && value == value.roundToDouble()
    ? value.toInt()
    : null;

List<Map<String, dynamic>> _records(Object? value) {
  if (value == null) return const [];
  if (value is! List) throw const FormatException('Invalid record list.');
  return value.map(_mapValue).toList();
}

Map<String, String> _stringMap(Object? value) {
  if (value == null || value is List && value.isEmpty) return const {};
  final map = _mapValue(value);
  return {
    for (final entry in map.entries)
      if (entry.value is String) entry.key: entry.value as String,
  };
}

Map<String, Map<String, String?>> _optionGroups(Object? value) {
  if (value == null || value is List && value.isEmpty) return const {};
  final groups = _mapValue(value);
  return {
    for (final group in groups.entries)
      group.key: {
        for (final option in _mapValue(group.value).entries)
          option.key: option.value is Map
              ? _mapValue(option.value)['thumbnail_url'] as String?
              : null,
      },
  };
}

String formatOptions(Map<String, String> options) =>
    options.entries.map((entry) => '${entry.key}: ${entry.value}').join(' · ');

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

  bool get canSubmitPayment =>
      status == 'pending_payment' || canResubmitPayment;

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
