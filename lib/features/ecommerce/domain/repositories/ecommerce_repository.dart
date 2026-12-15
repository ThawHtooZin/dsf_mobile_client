import 'dart:typed_data';

import '../entities/commerce_models.dart';

abstract interface class EcommerceRepository {
  Future<List<ShopItem>> getShopItems();
  Future<List<ShopCategory>> getCategories();
  Future<ShopItem> getShopItem(int itemId);
  Future<Cart> getCart();
  Future<Cart> addCartItem(int itemId, int quantity, {int? variantId});
  Future<Cart> updateCartItem(int lineId, int quantity, {int? variantId});
  Future<Cart> removeCartItem(int lineId, {int? variantId});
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
