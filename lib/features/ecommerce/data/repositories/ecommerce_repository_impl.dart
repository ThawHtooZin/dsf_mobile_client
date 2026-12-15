import 'dart:typed_data';

import '../../domain/entities/commerce_models.dart';
import '../../domain/repositories/ecommerce_repository.dart';
import '../datasources/ecommerce_remote_data_source.dart';

class EcommerceRepositoryImpl implements EcommerceRepository {
  const EcommerceRepositoryImpl(this._remoteDataSource);

  final EcommerceRemoteDataSource _remoteDataSource;

  @override
  Future<List<ShopItem>> getShopItems() => _remoteDataSource.getShopItems();

  @override
  Future<List<ShopCategory>> getCategories() =>
      _remoteDataSource.getCategories();

  @override
  Future<ShopItem> getShopItem(int itemId) =>
      _remoteDataSource.getShopItem(itemId);

  @override
  Future<Cart> getCart() => _remoteDataSource.getCart();

  @override
  Future<Cart> addCartItem(int itemId, int quantity, {int? variantId}) =>
      _remoteDataSource.addCartItem(itemId, quantity, variantId: variantId);

  @override
  Future<Cart> updateCartItem(int lineId, int quantity, {int? variantId}) =>
      _remoteDataSource.updateCartItem(lineId, quantity, variantId: variantId);

  @override
  Future<Cart> removeCartItem(int lineId, {int? variantId}) =>
      _remoteDataSource.removeCartItem(lineId, variantId: variantId);

  @override
  Future<Cart> clearCart() => _remoteDataSource.clearCart();

  @override
  Future<ShopOrder> checkout(Map<String, String> delivery) =>
      _remoteDataSource.checkout(delivery);

  @override
  Future<List<PaymentMethod>> getPaymentMethods() =>
      _remoteDataSource.getPaymentMethods();

  @override
  Future<ShopOrder> getOrder(int orderId) =>
      _remoteDataSource.getOrder(orderId);

  @override
  Future<OrdersPage> getOrders(int page) => _remoteDataSource.getOrders(page);

  @override
  Future<void> cancelOrder(int orderId) =>
      _remoteDataSource.cancelOrder(orderId);

  @override
  Future<ShopOrder> submitPayment({
    required int orderId,
    required int paymentMethodId,
    required int amount,
    required Uint8List slipBytes,
    required String fileName,
  }) => _remoteDataSource.submitPayment(
    orderId: orderId,
    paymentMethodId: paymentMethodId,
    amount: amount,
    slipBytes: slipBytes,
    fileName: fileName,
  );

  @override
  Future<Uint8List> getPaymentSlip(int orderId, int paymentId) =>
      _remoteDataSource.getPaymentSlip(orderId, paymentId);
}
