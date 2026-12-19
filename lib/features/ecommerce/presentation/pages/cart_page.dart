import 'package:dhamma_school_foundation/core/theme/dsf_theme.dart';
import 'package:dhamma_school_foundation/core/navigation/page_links.dart';
import 'package:dhamma_school_foundation/core/navigation/main_tab_shell.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/commerce_models.dart';
import '../providers/ecommerce_providers.dart';
import '../widgets/ecommerce_widgets.dart';

class CartPage extends ConsumerStatefulWidget {
  const CartPage({super.key});

  @override
  ConsumerState<CartPage> createState() => _CartPageState();
}

class _CartPageState extends ConsumerState<CartPage> {
  final _pendingItemIds = <int>{};
  bool _isClearing = false;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final cartState = ref.watch(cartStateProvider);
    return EcommerceScaffold(
      title: tr("Cart"),
      actions: [
        TextButton(
          onPressed: _isClearing ? null : _confirmClear,
          child: Text(tr("Clear Cart"), style: TextStyle(color: Colors.white)),
        ),
      ],
      body: cartState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => CommerceErrorPanel(
          error: error,
          onRetry: () => ref.read(cartStateProvider.notifier).refresh(),
        ),
        data: (cart) => _buildCart(cart),
      ),
    );
  }

  Widget _buildCart(Cart cart) {
    if (cart.items.isEmpty) {
      return CommerceEmptyPanel(
        title: tr("Your cart is empty"),
        message: tr("Browse the shop and add available items to your cart."),
        action: FilledButton(
          onPressed: () => MainTabs.shop(context),
          child: Text(tr("Continue Shopping")),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.read(cartStateProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: cart.items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final line = cart.items[index];
                return _CartLineCard(
                  line: line,
                  busy: _pendingItemIds.contains(line.lineId),
                  onQuantityChanged: (quantity) =>
                      _mutate(line.lineId, () async {
                        await ref
                            .read(cartStateProvider.notifier)
                            .updateItem(
                              line.lineId,
                              quantity,
                              variantId: line.variantId,
                            );
                      }),
                  onRemove: () => _mutate(line.lineId, () async {
                    await ref
                        .read(cartStateProvider.notifier)
                        .removeItem(line.lineId, variantId: line.variantId);
                  }),
                );
              },
            ),
          ),
        ),
        Card(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(tr("Subtotal"))),
                    Flexible(
                      child: Text(
                        formatMmk(cart.subtotal),
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: _pendingItemIds.isNotEmpty
                      ? null
                      : () => PageLinks.open(context, '/checkout'),
                  child: Text(tr("Continue to Checkout")),
                ),
                OutlinedButton(
                  onPressed: () => MainTabs.shop(context),
                  child: Text(tr("Continue Shopping")),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr("Clear cart?")),
        content: Text(tr("This removes all items from your cart.")),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr("Keep Cart")),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr("Clear Cart")),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }

    setState(() => _isClearing = true);
    try {
      await ref.read(cartStateProvider.notifier).clear();
    } catch (error) {
      _showError(error);
    } finally {
      if (mounted) {
        setState(() => _isClearing = false);
      }
    }
  }

  Future<void> _mutate(int itemId, Future<void> Function() action) async {
    setState(() => _pendingItemIds.add(itemId));
    try {
      await action();
    } catch (error) {
      _showError(error);
    } finally {
      if (mounted) {
        setState(() => _pendingItemIds.remove(itemId));
      }
    }
  }

  void _showError(Object error) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(tr(commerceErrorMessage(error)))));
  }
}

class _CartLineCard extends StatelessWidget {
  const _CartLineCard({
    required this.line,
    required this.busy,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  final CartLine line;
  final bool busy;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < 380 ||
            MediaQuery.textScalerOf(context).scale(1) > 1.2;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: compact ? _compactLayout(context) : _wideLayout(context),
          ),
        );
      },
    );
  }

  Widget _compactLayout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                width: 56,
                child: ItemImage(url: line.imageUrl, height: 56, width: 56),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: _itemDetails(context, showQuantity: false)),
            _removeButton(),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: Text(tr("Quantity"))),
            Flexible(
              child: busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(formatMmk(line.subtotal), textAlign: TextAlign.end),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: QuantityControl(
            quantity: line.quantity,
            maximum: line.maxStock,
            onChanged: busy ? (_) {} : onQuantityChanged,
          ),
        ),
      ],
    );
  }

  Widget _wideLayout(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            width: 64,
            child: ItemImage(url: line.imageUrl, height: 64, width: 64),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: _itemDetails(context)),
        Column(
          children: [
            _removeButton(),
            if (busy)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Text(formatMmk(line.subtotal)),
          ],
        ),
      ],
    );
  }

  Widget _itemDetails(BuildContext context, {bool showQuantity = true}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(line.category, style: Theme.of(context).textTheme.labelSmall),
        Text(
          line.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        if (line.optionValues.isNotEmpty)
          Text(formatOptions(line.optionValues)),
        Text(
          formatMmk(line.unitPrice),
          style: const TextStyle(
            color: Color(0xFF126B36),
            fontWeight: FontWeight.w700,
          ),
        ),
        if (line.quantity > line.maxStock || !line.isActive)
          Text(
            tr("Availability changed. Reduce quantity or remove item."),
            style: TextStyle(
              color: Colors.red,
              fontSize: DsfTypography.caption,
            ),
          ),
        if (showQuantity)
          QuantityControl(
            quantity: line.quantity,
            maximum: line.maxStock,
            onChanged: busy ? (_) {} : onQuantityChanged,
          ),
      ],
    );
  }

  Widget _removeButton() {
    return IconButton(
      tooltip: trFormat("Remove {p0}", [line.name]),
      onPressed: busy ? null : onRemove,
      icon: const Icon(Icons.delete_outline),
    );
  }
}
