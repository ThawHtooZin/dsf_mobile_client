import 'package:dsf_mobile_client/features/ecommerce/domain/entities/commerce_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'shop items preserve API stock boundaries and nullable descriptions',
    () {
      final item = ShopItem.fromJson({
        'id': 8,
        'name': 'Core Textbook',
        'category': 'Textbooks',
        'description': null,
        'price': 3500,
        'image_url': 'https://example.test/book.png',
        'max_stock': 0,
      });

      expect(item.id, 8);
      expect(item.description, isNull);
      expect(item.maxStock, 0);
      expect(
        () => ShopItem.fromJson({
          'id': 8,
          'name': 'Core Textbook',
          'category': 'Textbooks',
          'price': 3500,
          'image_url': '',
          'max_stock': -1,
        }),
        throwsFormatException,
      );
    },
  );

  test('cart totals count quantities and validate response records', () {
    final cart = Cart.fromJson({
      'id': 4,
      'items': [
        {
          'item_id': 8,
          'name': 'Core Textbook',
          'category': 'Textbooks',
          'image_url': '',
          'is_active': true,
          'max_stock': 3,
          'unit_price': 3500,
          'quantity': 2,
          'subtotal': 7000,
        },
      ],
      'subtotal': 7000,
    });

    expect(cart.itemCount, 2);
    expect(cart.items.single.maxStock, 3);
    expect(
      () => Cart.fromJson({'id': 4, 'items': 'invalid', 'subtotal': 0}),
      throwsFormatException,
    );
  });

  test('orders map backend statuses and eligible actions', () {
    final pending = _order('pending_payment');
    final rejected = _order('payment_rejected');
    final delivered = _order('delivered');

    expect(pending.statusLabel, 'Ordered');
    expect(pending.canCancel, isTrue);
    expect(pending.canResubmitPayment, isFalse);
    expect(rejected.statusLabel, 'Payment Rejected');
    expect(rejected.canResubmitPayment, isTrue);
    expect(rejected.canCancel, isFalse);
    expect(delivered.canCancel, isFalse);
  });
}

ShopOrder _order(String status) => ShopOrder.fromJson({
  'id': 13,
  'order_number': 'DSF-ORDER-0013',
  'delivery_name': 'Aung Aung',
  'phone': '09123456789',
  'address': '12 Main Street',
  'township': 'Sanchaung',
  'subtotal': 7000,
  'total_amount': 7000,
  'status': status,
  'rejection_reason': null,
  'created_at': '2026-12-05T10:00:00Z',
  'items': [
    {
      'item_name': 'Core Textbook',
      'unit_price': 3500,
      'quantity': 2,
      'subtotal': 7000,
    },
  ],
  'payments': [],
});
