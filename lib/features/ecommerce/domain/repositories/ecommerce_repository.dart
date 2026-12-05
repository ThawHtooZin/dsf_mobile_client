import 'dart:typed_data';

import '../entities/commerce_models.dart';

abstract interface class EcommerceRepository {
  Future<List<ShopItem>> getShopItems();
  Future<ShopItem> getShopItem(int itemId);
  Future<Cart> getCart();
  Future<Cart> addCartItem(int itemId, int quantity);
  Future<Cart> updateCartItem(int itemId, int quantity);
  Future<Cart> removeCartItem(int itemId);
  Future<Cart> clearCart();
  Future<ShopOrder> checkout(Map<String, String> delivery);
  Future<List<PaymentMethod>> getPaymentMethods();
  Future<ShopOrder> getOrder(int orderId);
  Future<OrdersPage> getOrders(int page);
  Future<void> cancelOrder(int orderId);
  Future<ShopOrder> submitPayment({
    required int orderId,
    required int paymentMethodId,
    required int amount,
    required Uint8List slipBytes,
    required String fileName,
  });
  Future<Uint8List> getPaymentSlip(int orderId, int paymentId);
}
