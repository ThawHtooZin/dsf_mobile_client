import 'dart:typed_data';

import 'package:dhamma_school_foundation/features/auth/domain/entities/auth_user.dart';
import 'package:dhamma_school_foundation/features/auth/domain/repositories/auth_repository.dart';
import 'package:dhamma_school_foundation/features/ecommerce/domain/entities/commerce_models.dart';
import 'package:dhamma_school_foundation/features/ecommerce/domain/repositories/ecommerce_repository.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/providers/ecommerce_providers.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/widgets/payment_slip_picker.dart';

const testShopItem = ShopItem(
  id: 8,
  name: 'Grade 1 Core Textbook',
  category: 'Textbooks',
  description: 'Core textbook',
  price: 3500,
  imageUrl: '',
  maxStock: 4,
);

const testCartLine = CartLine(
  itemId: 8,
  name: 'Grade 1 Core Textbook',
  category: 'Textbooks',
  imageUrl: '',
  isActive: true,
  maxStock: 4,
  unitPrice: 3500,
  quantity: 2,
  subtotal: 7000,
);

const testCart = Cart(id: 1, items: [testCartLine], subtotal: 7000);

const testPaymentMethod = PaymentMethod(
  id: 2,
  name: 'KPay',
  accountName: 'DSF Shop',
  accountNumber: '09123456789',
  instructions: 'Transfer to this account.',
);

const testOrder = ShopOrder(
  id: 13,
  orderNumber: 'DSF-ORDER-0013',
  deliveryName: 'Aung Aung',
  phone: '09123456789',
  address: '12 Main Street',
  township: 'Sanchaung',
  subtotal: 7000,
  totalAmount: 7000,
  status: 'pending_payment',
  rejectionReason: null,
  createdAt: null,
  items: [
    OrderLine(
      name: 'Grade 1 Core Textbook',
      unitPrice: 3500,
      quantity: 2,
      subtotal: 7000,
    ),
  ],
  payments: [],
);

class FakeEcommerceRepository implements EcommerceRepository {
  FakeEcommerceRepository({
    Cart initialCart = const Cart.empty(),
    this.items = const [testShopItem],
    this.methods = const [testPaymentMethod],
    ShopOrder initialOrder = testOrder,
    this.ordersPage = const OrdersPage(
      orders: [testOrder],
      currentPage: 1,
      lastPage: 1,
    ),
    this.pageTwo,
  }) : cart = initialCart,
       order = initialOrder;

  FakeEcommerceRepository.emptyOrders({Cart initialCart = const Cart.empty()})
    : this(
        initialCart: initialCart,
        ordersPage: const OrdersPage(orders: [], currentPage: 1, lastPage: 1),
      );

  FakeEcommerceRepository.withSecondPage({required ShopOrder nextOrder})
    : this(
        ordersPage: const OrdersPage(
          orders: [testOrder],
          currentPage: 1,
          lastPage: 2,
        ),
        pageTwo: OrdersPage(orders: [nextOrder], currentPage: 2, lastPage: 2),
      );

  Cart cart;
  final List<ShopItem> items;
  final List<PaymentMethod> methods;
  ShopOrder order;
  final OrdersPage ordersPage;
  final OrdersPage? pageTwo;
  Object? cartMutationError;
  Object? checkoutError;
  Future<void>? checkoutGate;
  Object? paymentError;
  Object? slipError;
  int? addedItemId;
  int? addedVariantId;
  int? addedQuantity;
  Map<String, String>? delivery;
  int checkoutCalls = 0;
  int cancelCalls = 0;
  int paymentSubmissionCalls = 0;

  @override
  Future<List<ShopItem>> getShopItems() async => items;

  @override
  Future<List<ShopCategory>> getCategories() async => const [];

  @override
  Future<ShopItem> getShopItem(int itemId) async => items.firstWhere(
    (item) => item.id == itemId,
    orElse: () => throw StateError('Item not found'),
  );

  @override
  Future<Cart> getCart() async => cart;

  @override
  Future<Cart> addCartItem(int itemId, int quantity, {int? variantId}) async {
    if (cartMutationError case final error?) {
      throw error;
    }
    addedItemId = itemId;
    addedVariantId = variantId;
    addedQuantity = quantity;
    final item = items.firstWhere((value) => value.id == itemId);
    final current = cart.items.where((line) => line.itemId != itemId).toList();
    final existing = cart.items
        .where((line) => line.itemId == itemId)
        .firstOrNull;
    final totalQuantity = (existing?.quantity ?? 0) + quantity;
    final line = CartLine(
      itemId: item.id,
      name: item.name,
      category: item.category,
      imageUrl: item.imageUrl,
      isActive: true,
      maxStock: item.maxStock,
      unitPrice: item.price,
      quantity: totalQuantity,
      subtotal: item.price * totalQuantity,
    );
    cart = Cart(
      id: 1,
      items: [...current, line],
      subtotal: [
        ...current,
        line,
      ].fold(0, (total, value) => total + value.subtotal),
    );
    return cart;
  }

  @override
  Future<Cart> updateCartItem(
    int itemId,
    int quantity, {
    int? variantId,
  }) async {
    if (cartMutationError case final error?) {
      throw error;
    }
    final updatedItems = cart.items.map((line) {
      if (line.itemId != itemId) {
        return line;
      }
      return CartLine(
        itemId: line.itemId,
        name: line.name,
        category: line.category,
        imageUrl: line.imageUrl,
        isActive: line.isActive,
        maxStock: line.maxStock,
        unitPrice: line.unitPrice,
        quantity: quantity,
        subtotal: line.unitPrice * quantity,
      );
    }).toList();
    cart = Cart(
      id: cart.id,
      items: updatedItems,
      subtotal: updatedItems.fold(0, (total, line) => total + line.subtotal),
    );
    return cart;
  }

  @override
  Future<Cart> removeCartItem(int itemId, {int? variantId}) async {
    if (cartMutationError case final error?) {
      throw error;
    }
    final remaining = cart.items
        .where((line) => line.itemId != itemId)
        .toList();
    cart = Cart(
      id: cart.id,
      items: remaining,
      subtotal: remaining.fold(0, (total, line) => total + line.subtotal),
    );
    return cart;
  }

  @override
  Future<Cart> clearCart() async {
    if (cartMutationError case final error?) {
      throw error;
    }
    cart = const Cart.empty();
    return cart;
  }

  @override
  Future<ShopOrder> checkout(Map<String, String> delivery) async {
    checkoutCalls++;
    this.delivery = delivery;
    if (checkoutGate case final gate?) {
      await gate;
    }
    if (checkoutError case final error?) {
      throw error;
    }
    cart = const Cart.empty();
    return order;
  }

  @override
  Future<List<PaymentMethod>> getPaymentMethods() async => methods;

  @override
  Future<ShopOrder> getOrder(int orderId) async => order;

  @override
  Future<OrdersPage> getOrders(int page) async =>
      page == 2 ? pageTwo ?? ordersPage : ordersPage;

  @override
  Future<void> cancelOrder(int orderId) async {
    cancelCalls++;
    order = ShopOrder(
      id: order.id,
      orderNumber: order.orderNumber,
      deliveryName: order.deliveryName,
      phone: order.phone,
      address: order.address,
      township: order.township,
      subtotal: order.subtotal,
      totalAmount: order.totalAmount,
      status: 'cancelled',
      rejectionReason: order.rejectionReason,
      createdAt: order.createdAt,
      items: order.items,
      payments: order.payments,
    );
  }

  @override
  Future<ShopOrder> submitPayment({
    required int orderId,
    required int paymentMethodId,
    required int amount,
    required Uint8List slipBytes,
    required String fileName,
  }) async {
    paymentSubmissionCalls++;
    if (paymentError case final error?) {
      throw error;
    }
    order = ShopOrder(
      id: order.id,
      orderNumber: order.orderNumber,
      deliveryName: order.deliveryName,
      phone: order.phone,
      address: order.address,
      township: order.township,
      subtotal: order.subtotal,
      totalAmount: order.totalAmount,
      status: 'payment_submitted',
      rejectionReason: null,
      createdAt: order.createdAt,
      items: order.items,
      payments: [
        OrderPayment(
          id: 33,
          amount: amount,
          status: 'pending',
          rejectionReason: null,
          slipUrl: null,
        ),
      ],
    );
    return order;
  }

  @override
  Future<Uint8List> getPaymentSlip(int orderId, int paymentId) async {
    if (slipError case final error?) {
      throw error;
    }
    return Uint8List.fromList([1, 2, 3]);
  }
}

class TestCartStateController extends CartStateController {
  TestCartStateController(this.initialCart);

  final Cart initialCart;

  @override
  Future<Cart> build() async => initialCart;
}

class FakePaymentSlipPicker implements PaymentSlipPicker {
  FakePaymentSlipPicker(this.result);

  final SelectedPaymentSlip? result;

  @override
  Future<SelectedPaymentSlip?> pickImage() async => result;
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.user, this.loginUser});

  final AuthUser? user;
  final AuthUser? loginUser;

  @override
  Future<AuthUser?> getCurrentUser() async => user;

  @override
  Future<AuthUser> login({required String email, required String password}) {
    final authenticatedUser = loginUser ?? user;
    if (authenticatedUser == null) {
      return Future.error(StateError('No authenticated user was configured.'));
    }
    return Future.value(authenticatedUser);
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {}
}
