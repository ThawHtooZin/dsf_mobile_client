import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/commerce_models.dart';
import '../providers/ecommerce_providers.dart';
import '../widgets/ecommerce_widgets.dart';

class ItemDetailPage extends ConsumerStatefulWidget {
  const ItemDetailPage({required this.itemId, super.key});

  final int itemId;

  @override
  ConsumerState<ItemDetailPage> createState() => _ItemDetailPageState();
}

class _ItemDetailPageState extends ConsumerState<ItemDetailPage> {
  int _quantity = 1;
  bool _isAdding = false;

  @override
  Widget build(BuildContext context) {
    final itemState = ref.watch(shopItemProvider(widget.itemId));
    final cart = ref.watch(cartStateProvider).asData?.value;

    return EcommerceScaffold(
      title: 'Item Detail',
      backLocation: '/shop',
      actions: [
        CartBadgeButton(
          count: cart?.itemCount ?? 0,
          onPressed: () => context.push('/cart'),
        ),
      ],
      body: itemState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => CommerceErrorPanel(
          error: error,
          onRetry: () => ref.invalidate(shopItemProvider(widget.itemId)),
        ),
        data: _buildDetails,
      ),
    );
  }

  Widget _buildDetails(ShopItem item) {
    final available = item.maxStock > 0;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: ItemImage(url: item.imageUrl, height: 260),
        ),
        const SizedBox(height: 14),
        Text(item.category, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 4),
        Text(item.name, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          formatMmk(item.price),
          style: const TextStyle(
            color: Color(0xFF126B36),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          available ? '${item.maxStock} available' : 'Currently unavailable',
        ),
        if (item.description?.isNotEmpty ?? false) ...[
          const SizedBox(height: 16),
          Text(item.description!),
        ],
        const SizedBox(height: 20),
        if (available)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Quantity'),
              QuantityControl(
                quantity: _quantity.clamp(1, item.maxStock),
                maximum: item.maxStock,
                onChanged: (value) => setState(() => _quantity = value),
              ),
            ],
          )
        else
          const Text('This item is no longer available for purchase.'),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: !available || _isAdding ? null : () => _add(item),
          icon: _isAdding
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.add_shopping_cart),
          label: const Text('Add to Cart'),
        ),
      ],
    );
  }

  Future<void> _add(ShopItem item) async {
    if (_isAdding) {
      return;
    }
    setState(() => _isAdding = true);
    try {
      if (!await ensureCustomerSignIn(context, ref)) {
        return;
      }
      if (!mounted) {
        return;
      }
      await ref
          .read(cartStateProvider.notifier)
          .addItem(item.id, _quantity.clamp(1, item.maxStock));
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Added to your cart.')));
      }
    } catch (error) {
      if (mounted) {
        ref.invalidate(shopItemProvider(widget.itemId));
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(commerceErrorMessage(error))));
      }
    } finally {
      if (mounted) {
        setState(() => _isAdding = false);
      }
    }
  }
}
