import 'package:dhamma_school_foundation/core/navigation/main_tab_shell.dart';
import 'package:dhamma_school_foundation/core/navigation/page_back.dart';
import 'package:dhamma_school_foundation/core/navigation/page_links.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../../shared/widgets/deadline_loading_indicator.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../../features/home/presentation/widgets/home_bottom_navigation.dart';
import '../../../../features/home/presentation/widgets/tab_swipe_region.dart';
import '../../domain/failures/commerce_failure.dart';

class EcommerceScaffold extends StatelessWidget {
  const EcommerceScaffold({
    required this.title,
    required this.body,
    this.actions,
    this.backLocation = '/shop',
    this.showBack = true,
    this.enableHomeShopSwipes = false,
    super.key,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final String backLocation;
  final bool showBack;
  final bool enableHomeShopSwipes;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final scaffold = Scaffold(
      appBar: AppBar(
        title: Text(tr(title), maxLines: 1, overflow: TextOverflow.ellipsis),
        leading: showBack ? PageBackButton(fallback: backLocation) : null,
        actions: actions,
      ),
      body: body,
      bottomNavigationBar: enableHomeShopSwipes
          ? HomeBottomNavigation(
              currentIndex: 1,
              onTap: (index) {
                if (index == 0) {
                  MainTabs.home(context);
                } else if (index == 1) {
                  MainTabs.shop(context);
                }
              },
            )
          : null,
    );
    if (!enableHomeShopSwipes) {
      return showBack
          ? PageBackScope(fallback: backLocation, child: scaffold)
          : scaffold;
    }

    return TabSwipeRegion(
      onSwipeRight: () => MainTabs.home(context),
      onSwipeLeft: () => PageLinks.open(context, '/more'),
      child: scaffold,
    );
  }
}

class CommerceErrorPanel extends StatelessWidget {
  const CommerceErrorPanel({
    required this.error,
    required this.onRetry,
    super.key,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DsfSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 38),
            const SizedBox(height: DsfSpacing.md),
            Text(tr(commerceErrorMessage(error)), textAlign: TextAlign.center),
            const SizedBox(height: DsfSpacing.md),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(tr("Retry")),
            ),
          ],
        ),
      ),
    );
  }
}

class CommerceEmptyPanel extends StatelessWidget {
  const CommerceEmptyPanel({
    required this.title,
    required this.message,
    this.action,
    super.key,
  });

  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DsfSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.shopping_bag_outlined, size: 42),
            const SizedBox(height: DsfSpacing.md),
            Text(tr(title), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: DsfSpacing.xs),
            Text(tr(message), textAlign: TextAlign.center),
            if (action != null) ...[
              const SizedBox(height: DsfSpacing.md),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

class CartBadgeButton extends StatelessWidget {
  const CartBadgeButton({
    required this.count,
    required this.onPressed,
    super.key,
  });

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return IconButton(
      tooltip: tr("Open Cart"),
      onPressed: onPressed,
      icon: Badge(
        isLabelVisible: count > 0,
        label: AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(scale: animation, child: child),
          ),
          child: Text('$count', key: ValueKey(count)),
        ),
        child: const Icon(Icons.shopping_cart_outlined),
      ),
    );
  }
}

// Share one cache manager across product cards, galleries, and the cart.
final _productImageCache = CacheManager(
  Config(
    'productImages',
    stalePeriod: const Duration(days: 30),
    maxNrOfCacheObjects: 200,
  ),
);

class ItemImage extends StatelessWidget {
  const ItemImage({
    required this.url,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    super.key,
  });

  final String url;
  final double? height;
  final double? width;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final imageUri = Uri.tryParse(url);
    if (url.isEmpty || imageUri?.path.toLowerCase().endsWith('.svg') == true) {
      return _placeholder(loading: false);
    }
    return CachedNetworkImage(
      imageUrl: url,
      cacheManager: _productImageCache,
      height: height,
      width: width ?? double.infinity,
      fit: fit,
      placeholder: (context, url) => SizedBox(
        height: height,
        width: width ?? double.infinity,
        child: ColoredBox(
          color: DsfColors.background,
          child: DeadlineLoadingIndicator(key: ValueKey(url)),
        ),
      ),
      errorWidget: (context, url, error) => _placeholder(loading: false),
    );
  }

  Widget _placeholder({required bool loading}) => SizedBox(
    height: height,
    width: width ?? double.infinity,
    child: ColoredBox(
      color: DsfColors.background,
      child: Center(
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.image_not_supported_outlined, size: 34),
      ),
    ),
  );
}

Future<bool> ensureCustomerSignIn(BuildContext context, WidgetRef ref) async {
  final user = await ref.read(authStateProvider.future);
  if (user != null) {
    return true;
  }
  if (context.mounted) {
    PageLinks.open(
      context,
      Uri(
        path: '/sign-in',
        queryParameters: {'next': GoRouterState.of(context).uri.toString()},
      ).toString(),
    );
  }
  return false;
}

class QuantityControl extends StatelessWidget {
  const QuantityControl({
    required this.quantity,
    required this.maximum,
    required this.onChanged,
    this.minimum = 1,
    super.key,
  });

  final int quantity;
  final int maximum;
  final int minimum;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: tr("Decrease quantity"),
          visualDensity: VisualDensity.compact,
          onPressed: quantity <= minimum ? null : () => onChanged(quantity - 1),
          icon: const Icon(Icons.remove),
        ),
        Text('$quantity', key: const ValueKey('quantity-value')),
        IconButton(
          tooltip: tr("Increase quantity"),
          visualDensity: VisualDensity.compact,
          onPressed: quantity >= maximum ? null : () => onChanged(quantity + 1),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

String commerceErrorMessage(Object error) {
  if (error is CommerceFailure) {
    return error.message;
  }
  return 'Something went wrong. Please try again.';
}

String formatMmk(int amount) => '${displayNumber(amount)} MMK';

String commerceStatusText(String status) => tr(switch (status) {
  'approved' => 'approved',
  'rejected' => 'rejected',
  'pending' => 'pending',
  'submitted' => 'Payment Submitted',
  _ => status,
});
