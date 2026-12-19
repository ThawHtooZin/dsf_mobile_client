import 'package:dhamma_school_foundation/features/ecommerce/domain/entities/commerce_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('catalog and cart preserve variant options from Laravel', () {
    final item = ShopItem.fromJson({
      'id': 8,
      'name': 'Book',
      'category': 'Books',
      'category_id': 3,
      'category_name_mm': null,
      'description': null,
      'price': 3500,
      'image_url': 'book.jpg',
      'max_stock': 4,
      'options': {
        'Grade': {
          'G1': {'thumbnail_url': 'g1.jpg'},
          'G2': {'thumbnail_url': null},
        },
      },
      'variants': [
        {
          'id': 22,
          'option_values': {'Grade': 'G2'},
          'price': 5000,
          'stock_quantity': 2,
          'is_active': true,
          'is_default': false,
          'button_images': {'Grade': 'g2.jpg'},
          'images': [
            {'id': 1, 'image_url': 'g2.jpg'},
            {'id': 2, 'image_url': 'back.jpg'},
          ],
        },
      ],
    });
    expect(item.categoryId, 3);
    expect(item.optionGroups['Grade']?['G1'], 'g1.jpg');
    expect(item.variants.single.images, ['g2.jpg', 'back.jpg']);
    expect(item.variants.single.optionValues, {'Grade': 'G2'});
    final line = CartLine.fromJson({
      'cart_item_id': 11,
      'variant_id': 22,
      'item_id': 8,
      'name': 'Book',
      'category': 'Books',
      'image_url': '',
      'is_active': true,
      'max_stock': 2,
      'unit_price': 5000,
      'quantity': 1,
      'subtotal': 5000,
      'option_values': {'Grade': 'G2'},
    });
    expect(line.lineId, 11);
    expect(line.variantId, 22);
    expect(formatOptions(line.optionValues), 'Grade: G2');
  });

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

  test('payment methods accept the production phone-number contract', () {
    final method = PaymentMethod.fromJson({
      'id': 3,
      'name': 'AYA Pay',
      'account_name': 'Fixture Account',
      'phone_number': '09000000000',
      'available': true,
    });
    expect(method.accountNumber, '09000000000');
    expect(method.instructions, isEmpty);

    final legacy = PaymentMethod.fromJson({
      'id': 4,
      'name': 'Wave Pay',
      'account_name': 'Fixture Account',
      'account_number': '09111111111',
      'instructions': 'Use the order number.',
    });
    expect(legacy.accountNumber, '09111111111');
    expect(legacy.instructions, 'Use the order number.');
  });

  test('orders map backend statuses and eligible actions', () {
    final pending = _order('pending_payment');
    final rejected = _order('payment_rejected');
    final delivered = _order('delivered');

    expect(pending.statusLabel, 'Ordered');
    expect(pending.canCancel, isTrue);
    expect(pending.canResubmitPayment, isFalse);
    expect(pending.canSubmitPayment, isTrue);
    expect(rejected.statusLabel, 'Payment Rejected');
    expect(rejected.canResubmitPayment, isTrue);
    expect(rejected.canSubmitPayment, isTrue);
    expect(rejected.canCancel, isFalse);
    expect(delivered.canCancel, isFalse);
    expect(delivered.canSubmitPayment, isFalse);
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
