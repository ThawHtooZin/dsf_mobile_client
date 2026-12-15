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
  int? _selectedVariantId;
  int _imageIndex = 0;
  int _quantity = 1;
  bool _isAdding = false;

  @override
  void didUpdateWidget(covariant ItemDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemId != widget.itemId) {
      _selectedVariantId = null;
      _imageIndex = 0;
      _quantity = 1;
    }
  }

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

  ShopVariant? _selectedVariant(ShopItem item) {
    return item.variants
            .where((variant) => variant.id == _selectedVariantId)
            .firstOrNull ??
        item.variants
            .where((variant) => variant.isDefault && variant.purchasable)
            .firstOrNull ??
        item.variants.where((variant) => variant.purchasable).firstOrNull ??
        item.variants.firstOrNull;
  }

  void _selectOption(
    ShopItem item,
    ShopVariant current,
    String group,
    String value,
  ) {
    final candidates = item.variants
        .where(
          (variant) =>
              variant.purchasable && variant.optionValues[group] == value,
        )
        .toList();
    if (candidates.isEmpty) return;
    int matches(ShopVariant variant) => current.optionValues.entries
        .where(
          (entry) =>
              entry.key != group &&
              variant.optionValues[entry.key] == entry.value,
        )
        .length;
    candidates.sort((a, b) => matches(b).compareTo(matches(a)));
    setState(() {
      _selectedVariantId = candidates.first.id;
      _imageIndex = 0;
      _quantity = 1;
    });
  }

  Widget _buildDetails(ShopItem item) {
    final variant = _selectedVariant(item);
    final stock = variant?.stock ?? item.maxStock;
    final available = variant?.purchasable ?? stock > 0;
    final images = variant != null && variant.images.isNotEmpty
        ? variant.images
        : [item.imageUrl];
    final imageIndex = _imageIndex < images.length ? _imageIndex : 0;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: ItemImage(url: images[imageIndex], height: 260),
        ),
        if (images.length > 1)
          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(vertical: 6),
              itemCount: images.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, index) => InkWell(
                onTap: () => setState(() => _imageIndex = index),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: index == imageIndex
                          ? Theme.of(context).colorScheme.primary
                          : Colors.transparent,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: ItemImage(url: images[index], width: 60, height: 60),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 14),
        Text(item.category, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 4),
        Text(item.name, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          formatMmk(variant?.price ?? item.price),
          style: const TextStyle(
            color: Color(0xFF126B36),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(available ? '$stock available' : 'Currently unavailable'),
        if (variant != null)
          for (final group in item.optionGroups.entries) ...[
            const SizedBox(height: 16),
            Text(group.key, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in group.value.entries)
                  _OptionButton(
                    label: option.key,
                    imageUrl:
                        option.value ??
                        _optionImage(item, group.key, option.key),
                    selected: variant.optionValues[group.key] == option.key,
                    enabled: item.variants.any(
                      (candidate) =>
                          candidate.purchasable &&
                          candidate.optionValues[group.key] == option.key,
                    ),
                    onTap: () =>
                        _selectOption(item, variant, group.key, option.key),
                  ),
              ],
            ),
          ],
        const SizedBox(height: 20),
        if (available)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Quantity'),
              QuantityControl(
                quantity: _quantity.clamp(1, stock),
                maximum: stock,
                onChanged: (value) => setState(() => _quantity = value),
              ),
            ],
          ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: !available || _isAdding
              ? null
              : () => _add(item, variant, stock),
          icon: _isAdding
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.add_shopping_cart),
          label: const Text('Add to Cart'),
        ),
      ],
    );
  }

  String? _optionImage(ShopItem item, String group, String value) {
    final variant = item.variants
        .where((candidate) => candidate.optionValues[group] == value)
        .firstOrNull;
    return variant?.buttonImages[group] ?? variant?.images.firstOrNull;
  }

  Future<void> _add(ShopItem item, ShopVariant? variant, int stock) async {
    if (_isAdding) return;
    setState(() => _isAdding = true);
    try {
      if (!await ensureCustomerSignIn(context, ref) || !mounted) return;
      await ref
          .read(cartStateProvider.notifier)
          .addItem(item.id, _quantity.clamp(1, stock), variantId: variant?.id);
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
      if (mounted) setState(() => _isAdding = false);
    }
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.label,
    required this.imageUrl,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final String? imageUrl;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        onPressed: enabled ? onTap : null,
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: selected ? color : Colors.grey,
            width: selected ? 2 : 1,
          ),
          backgroundColor: selected ? color.withValues(alpha: 0.1) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (imageUrl != null && imageUrl!.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: ItemImage(url: imageUrl!, width: 32, height: 32),
              ),
              const SizedBox(width: 6),
            ],
            Text(label),
          ],
        ),
      ),
    );
  }
}
