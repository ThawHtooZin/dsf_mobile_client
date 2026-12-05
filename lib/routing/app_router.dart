import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/providers/auth_state_provider.dart';
import '../features/auth/presentation/pages/register_page.dart';
import '../features/auth/presentation/pages/sign_in_page.dart';
import '../features/ecommerce/presentation/pages/cart_page.dart';
import '../features/ecommerce/presentation/pages/checkout_page.dart';
import '../features/ecommerce/presentation/pages/item_detail_page.dart';
import '../features/ecommerce/presentation/pages/order_detail_page.dart';
import '../features/ecommerce/presentation/pages/orders_page.dart';
import '../features/ecommerce/presentation/pages/payment_page.dart';
import '../features/ecommerce/presentation/pages/shop_page.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/landing/presentation/pages/landing_page.dart';
import '../features/more/presentation/pages/more_page.dart';

final pendingEcommerceLocationProvider =
    NotifierProvider<PendingEcommerceLocationController, String?>(
      PendingEcommerceLocationController.new,
    );

class PendingEcommerceLocationController extends Notifier<String?> {
  @override
  String? build() => null;

  void setLocation(String? location) {
    state = location;
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final location = state.matchedLocation;
      final isProtected = _isProtectedEcommerceLocation(location);
      final authState = ref.read(authStateProvider);
      final pendingLocation = ref.read(pendingEcommerceLocationProvider);

      if (authState.isLoading) {
        if (isProtected) {
          ref
              .read(pendingEcommerceLocationProvider.notifier)
              .setLocation(state.uri.toString());
          return '/home';
        }
        return null;
      }

      if (authState.hasError) {
        if (isProtected) {
          ref
              .read(pendingEcommerceLocationProvider.notifier)
              .setLocation(state.uri.toString());
          return '/more';
        }
        if (pendingLocation != null && location == '/home') {
          return '/more';
        }
        return null;
      }

      final isSignedIn = authState.asData?.value != null;
      if (isProtected && !isSignedIn) {
        final intendedLocation = state.uri.toString();
        ref
            .read(pendingEcommerceLocationProvider.notifier)
            .setLocation(intendedLocation);
        return Uri(
          path: '/sign-in',
          queryParameters: {'next': intendedLocation},
        ).toString();
      }

      if (pendingLocation != null && !isSignedIn && location == '/home') {
        return Uri(
          path: '/sign-in',
          queryParameters: {'next': pendingLocation},
        ).toString();
      }

      if (pendingLocation != null &&
          isSignedIn &&
          (location == '/home' || location == '/more')) {
        ref.read(pendingEcommerceLocationProvider.notifier).setLocation(null);
        return pendingLocation;
      }

      if (isProtected && isSignedIn) {
        ref.read(pendingEcommerceLocationProvider.notifier).setLocation(null);
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'landing',
        builder: (context, state) => const LandingPage(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: '/more',
        name: 'more',
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          name: 'more',
          child: const MorePage(),
          transitionDuration: const Duration(milliseconds: 280),
          reverseTransitionDuration: const Duration(milliseconds: 240),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curvedAnimation = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            final position = Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(curvedAnimation);

            return SlideTransition(position: position, child: child);
          },
        ),
      ),
      GoRoute(
        path: '/sign-in',
        name: 'sign-in',
        builder: (context, state) => const SignInPage(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/shop',
        name: 'shop',
        builder: (context, state) => const ShopPage(),
      ),
      GoRoute(
        path: '/shop/items/:itemId',
        name: 'item-detail',
        builder: (context, state) =>
            ItemDetailPage(itemId: int.parse(state.pathParameters['itemId']!)),
      ),
      GoRoute(
        path: '/cart',
        name: 'cart',
        builder: (context, state) => const CartPage(),
      ),
      GoRoute(
        path: '/checkout',
        name: 'checkout',
        builder: (context, state) => const CheckoutPage(),
      ),
      GoRoute(
        path: '/payment/:orderId',
        name: 'payment',
        builder: (context, state) =>
            PaymentPage(orderId: int.parse(state.pathParameters['orderId']!)),
      ),
      GoRoute(
        path: '/orders',
        name: 'orders',
        builder: (context, state) => const OrdersPage(),
      ),
      GoRoute(
        path: '/orders/:orderId',
        name: 'order-detail',
        builder: (context, state) => OrderDetailPage(
          orderId: int.parse(state.pathParameters['orderId']!),
        ),
      ),
    ],
  );

  ref.listen(authStateProvider, (previous, next) => router.refresh());
  ref.onDispose(router.dispose);
  return router;
});

bool _isProtectedEcommerceLocation(String location) {
  return location == '/cart' ||
      location == '/checkout' ||
      location == '/orders' ||
      location.startsWith('/orders/') ||
      location.startsWith('/payment/');
}
