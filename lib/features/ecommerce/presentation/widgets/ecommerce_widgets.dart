import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../../features/home/presentation/widgets/home_bottom_navigation.dart';
import '../../domain/failures/commerce_failure.dart';

class EcommerceScaffold extends StatelessWidget {
  const EcommerceScaffold({
    required this.title,
    required this.body,
    this.actions,
    this.backLocation = '/shop',
    this.showBack = true,
    super.key,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final String backLocation;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        leading: showBack
            ? IconButton(
                tooltip: 'Back',
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(backLocation);
                  }
                },
                icon: const Icon(Icons.arrow_back),
              )
            : null,
        actions: actions,
      ),
      body: body,
      bottomNavigationBar: HomeBottomNavigation(
        currentIndex: -1,
        onTap: (index) {
          if (index == 0) {
            context.go('/home');
          } else if (index == 1) {
            context.go('/shop');
          }
        },
      ),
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DsfSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 38),
            const SizedBox(height: DsfSpacing.md),
            Text(commerceErrorMessage(error), textAlign: TextAlign.center),
            const SizedBox(height: DsfSpacing.md),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DsfSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.shopping_bag_outlined, size: 42),
            const SizedBox(height: DsfSpacing.md),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: DsfSpacing.xs),
            Text(message, textAlign: TextAlign.center),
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
    return IconButton(
      tooltip: 'Open Cart',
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

class ItemImage extends StatelessWidget {
  const ItemImage({required this.url, this.height, this.width, super.key});

  final String url;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      height: height,
      width: width ?? double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => ColoredBox(
        color: DsfColors.background,
        child: SizedBox(
          height: height,
          child: const Center(
            child: Icon(Icons.image_not_supported_outlined, size: 34),
          ),
        ),
      ),
    );
  }
}

Future<bool> ensureCustomerSignIn(BuildContext context, WidgetRef ref) async {
  final user = await ref.read(authStateProvider.future);
  if (user != null) {
    return true;
  }
  if (context.mounted) {
    context.go(
      Uri(path: '/sign-in', queryParameters: {'next': '/shop'}).toString(),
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Decrease quantity',
          visualDensity: VisualDensity.compact,
          onPressed: quantity <= minimum ? null : () => onChanged(quantity - 1),
          icon: const Icon(Icons.remove),
        ),
        Text('$quantity', key: const ValueKey('quantity-value')),
        IconButton(
          tooltip: 'Increase quantity',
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

String formatMmk(int amount) {
  final digits = amount.toString();
  final formatted = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ',',
  );
  return '$formatted MMK';
}
