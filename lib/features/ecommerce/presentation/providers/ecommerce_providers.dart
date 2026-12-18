import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/loading_deadline.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../ecommerce_dependencies.dart';
import '../../domain/entities/commerce_models.dart';

final shopItemsProvider = FutureProvider<List<ShopItem>>((ref) {
  return withLoadingDeadlineFor(
    ref,
    () => ref.watch(ecommerceRepositoryProvider).getShopItems(),
  );
});

final shopCategoriesProvider = FutureProvider<List<ShopCategory>>((ref) {
  return withLoadingDeadlineFor(
    ref,
    () => ref.watch(ecommerceRepositoryProvider).getCategories(),
  );
});

final shopItemProvider = FutureProvider.family<ShopItem, int>((ref, itemId) {
  return withLoadingDeadlineFor(
    ref,
    () => ref.watch(ecommerceRepositoryProvider).getShopItem(itemId),
  );
});

final paymentMethodsProvider = FutureProvider<List<PaymentMethod>>((ref) {
  return withLoadingDeadlineFor(
    ref,
    () => ref.watch(ecommerceRepositoryProvider).getPaymentMethods(),
  );
});

final ordersPageProvider = FutureProvider.family<OrdersPage, int>((ref, page) {
  return withLoadingDeadlineFor(
    ref,
    () => ref.watch(ecommerceRepositoryProvider).getOrders(page),
  );
});

final shopOrderProvider = FutureProvider.family<ShopOrder, int>((ref, orderId) {
  return withLoadingDeadlineFor(
    ref,
    () => ref.watch(ecommerceRepositoryProvider).getOrder(orderId),
  );
});

final cartStateProvider = AsyncNotifierProvider<CartStateController, Cart>(
  CartStateController.new,
);

class CartStateController extends AsyncNotifier<Cart> {
  @override
  Future<Cart> build() async {
    final user = await ref.watch(authStateProvider.future);
    if (user == null) {
      return const Cart.empty();
    }
    return withLoadingDeadlineFor(
      ref,
      () => ref.watch(ecommerceRepositoryProvider).getCart(),
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => withLoadingDeadlineFor(
        ref,
        () => ref.read(ecommerceRepositoryProvider).getCart(),
      ),
    );
  }

  Future<void> addItem(int itemId, int quantity, {int? variantId}) {
    return _mutate(
      () => ref
          .read(ecommerceRepositoryProvider)
          .addCartItem(itemId, quantity, variantId: variantId),
    );
  }

  Future<void> updateItem(int lineId, int quantity, {int? variantId}) {
    return _mutate(
      () => ref
          .read(ecommerceRepositoryProvider)
          .updateCartItem(lineId, quantity, variantId: variantId),
    );
  }

  Future<void> removeItem(int lineId, {int? variantId}) {
    return _mutate(
      () => ref
          .read(ecommerceRepositoryProvider)
          .removeCartItem(lineId, variantId: variantId),
    );
  }

  Future<void> clear() {
    return _mutate(() => ref.read(ecommerceRepositoryProvider).clearCart());
  }

  Future<void> _mutate(Future<Cart> Function() action) async {
    try {
      state = AsyncData(await withLoadingDeadlineFor(ref, action));
    } catch (error, stackTrace) {
      try {
        state = AsyncData(
          await withLoadingDeadlineFor(
            ref,
            () => ref.read(ecommerceRepositoryProvider).getCart(),
          ),
        );
      } catch (refreshError, refreshStackTrace) {
        state = AsyncError(refreshError, refreshStackTrace);
      }
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
