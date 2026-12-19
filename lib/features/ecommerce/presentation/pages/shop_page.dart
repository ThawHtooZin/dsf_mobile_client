import 'dart:async';
import 'dart:ui' as ui;

import 'package:dhamma_school_foundation/core/theme/dsf_theme.dart';
import 'package:dhamma_school_foundation/core/navigation/page_links.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/commerce_models.dart';
import '../providers/ecommerce_providers.dart';
import '../widgets/ecommerce_widgets.dart';
import '../widgets/order_arrival_button.dart';

class ShopPage extends ConsumerStatefulWidget {
  const ShopPage({super.key});

  @override
  ConsumerState<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends ConsumerState<ShopPage> {
  final _searchController = TextEditingController();
  final _categoryScrollController = ScrollController();
  final _quantities = <int, int>{};
  int? _categoryId;
  String? _legacyCategory;
  int? _addingItemId;
  String _search = '';

  @override
  void dispose() {
    _searchController.dispose();
    _categoryScrollController.dispose();
    super.dispose();
  }

  void _selectCategory({int? id, String? legacy, BuildContext? anchor}) {
    setState(() {
      _categoryId = id;
      _legacyCategory = legacy;
    });
    _scrollToCategory(anchor);
  }

  void _scrollToCategory(BuildContext? anchor) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_categoryScrollController.hasClients) return;
      final duration = MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 280);
      if (anchor != null) {
        if (!anchor.mounted) return;
        final target = anchor.findRenderObject();
        if (target == null || !target.attached) return;
        unawaited(
          _categoryScrollController.position.ensureVisible(
            target,
            alignment: 0.04,
            duration: duration,
            curve: Curves.easeOutCubic,
          ),
        );
      } else if (duration == Duration.zero) {
        _categoryScrollController.jumpTo(0);
      } else {
        unawaited(
          _categoryScrollController.animateTo(
            0,
            duration: duration,
            curve: Curves.easeOutCubic,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final itemsState = ref.watch(shopItemsProvider);
    final categoriesState = ref.watch(shopCategoriesProvider);
    final cartState = ref.watch(cartStateProvider);
    final cart = cartState.asData?.value;

    return EcommerceScaffold(
      title: tr("Shop"),
      showBack: false,
      enableHomeShopSwipes: true,
      actions: [
        OrderArrivalButton(
          onOpenOrders: () => PageLinks.open(context, '/orders'),
          onOpenOrder: (id) => PageLinks.open(context, '/orders/$id'),
        ),
        CartBadgeButton(
          count: cart?.itemCount ?? 0,
          onPressed: () => PageLinks.open(context, '/cart'),
        ),
      ],
      body: itemsState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => CommerceErrorPanel(
          error: error,
          onRetry: () => ref.invalidate(shopItemsProvider),
        ),
        data: (items) => _buildShop(
          context,
          items,
          categoriesState.asData?.value ?? const [],
          cart,
        ),
      ),
    );
  }

  Widget _buildShop(
    BuildContext context,
    List<ShopItem> items,
    List<ShopCategory> categories,
    Cart? cart,
  ) {
    final filtered = items.where((item) {
      final matchesCategory =
          (_categoryId == null || item.categoryId == _categoryId) &&
          (_legacyCategory == null || item.category == _legacyCategory);
      final term = _search.trim().toLowerCase();
      final matchesSearch =
          term.isEmpty ||
          '${item.name} ${item.category} ${item.description ?? ''}'
              .toLowerCase()
              .contains(term);
      return matchesCategory && matchesSearch;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
          child: TextField(
            key: const ValueKey('shop-search-field'),
            controller: _searchController,
            onChanged: (value) => setState(() => _search = value),
            decoration: InputDecoration(
              hintText: tr("Search products..."),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.isEmpty
                  ? null
                  : IconButton(
                      tooltip: tr("Clear search"),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _search = '');
                      },
                      icon: const Icon(Icons.close),
                    ),
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        SingleChildScrollView(
          key: const ValueKey('shop-category-scroll'),
          controller: _categoryScrollController,
          primary: false,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              _CategoryLabel(
                label: tr("All"),
                selected: _categoryId == null && _legacyCategory == null,
                onTap: (_) => _selectCategory(),
              ),
              if (categories.isNotEmpty)
                for (final category in categories) ...[
                  const SizedBox(width: DsfSpacing.sm),
                  _CategoryLabel(
                    label: category.name,
                    selected:
                        _categoryId == category.id ||
                        (_categoryId == null &&
                            _legacyCategory == category.name),
                    onTap: (anchor) =>
                        _selectCategory(id: category.id, anchor: anchor),
                  ),
                ]
              else
                for (final category
                    in items.map((item) => item.category).toSet()) ...[
                  const SizedBox(width: DsfSpacing.sm),
                  _CategoryLabel(
                    label: category,
                    selected: _legacyCategory == category,
                    onTap: (anchor) =>
                        _selectCategory(legacy: category, anchor: anchor),
                  ),
                ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              trFormat(
                filtered.length == 1 ? "{p0} product" : "{p0} products",
                [displayNumber(filtered.length)],
              ),
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? CommerceEmptyPanel(
                  title: items.isEmpty
                      ? tr("Shop is empty")
                      : tr("No products found"),
                  message: items.isEmpty
                      ? tr("Available items will appear here.")
                      : tr("Try a different search or category."),
                  action: items.isEmpty
                      ? null
                      : TextButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _search = '';
                              _categoryId = null;
                              _legacyCategory = null;
                            });
                            _scrollToCategory(null);
                          },
                          child: Text(tr("Clear filters")),
                        ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 600 ? 3 : 2;
                    final textScale = MediaQuery.textScalerOf(context).scale(1);
                    final cardAspectRatio = columns == 2
                        ? 0.63 -
                              ((textScale - 1).clamp(0.0, 0.5) * 0.2).toDouble()
                        : 0.75;
                    return GridView.builder(
                      key: const ValueKey('shop-product-grid'),
                      padding: const EdgeInsets.fromLTRB(10, 4, 10, 12),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: cardAspectRatio,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        return _ShopItemCard(
                          item: item,
                          quantity: _quantities[item.id] ?? 1,
                          isAdding: _addingItemId == item.id,
                          onOpen: () =>
                              PageLinks.open(context, '/shop/items/${item.id}'),
                          onQuantityChanged: (quantity) {
                            setState(() => _quantities[item.id] = quantity);
                          },
                          onAdd: item.optionGroups.isNotEmpty
                              ? () => PageLinks.open(
                                  context,
                                  '/shop/items/${item.id}',
                                )
                              : () => _addToCart(item),
                        );
                      },
                    );
                  },
                ),
        ),
        if (cart != null && cart.itemCount > 0) _CartSummaryBar(cart: cart),
      ],
    );
  }

  Future<void> _addToCart(ShopItem item) async {
    if (_addingItemId != null) {
      return;
    }
    setState(() => _addingItemId = item.id);
    try {
      if (!await ensureCustomerSignIn(context, ref)) {
        return;
      }
      if (!mounted) {
        return;
      }
      await ref
          .read(cartStateProvider.notifier)
          .addItem(
            item.id,
            _quantities[item.id] ?? 1,
            variantId: item.variants
                .where((v) => v.isDefault && v.purchasable)
                .firstOrNull
                ?.id,
          );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr("Added to your cart."))));
    } catch (error) {
      if (!mounted) {
        return;
      }
      ref.invalidate(shopItemsProvider);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr(commerceErrorMessage(error)))));
    } finally {
      if (mounted) {
        setState(() => _addingItemId = null);
      }
    }
  }
}

class _ShopItemCard extends StatelessWidget {
  const _ShopItemCard({
    required this.item,
    required this.quantity,
    required this.isAdding,
    required this.onOpen,
    required this.onQuantityChanged,
    required this.onAdd,
  });

  final ShopItem item;
  final int quantity;
  final bool isAdding;
  final VoidCallback onOpen;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: InkWell(
              onTap: onOpen,
              child: ItemImage(url: item.image.thumbnail),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(7, 5, 7, 2),
            child: InkWell(
              onTap: onOpen,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: DsfTypography.caption,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    formatMmk(item.price),
                    maxLines: 1,
                    style: const TextStyle(
                      color: Color(0xFF126B36),
                      fontSize: DsfTypography.smallLabel,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (item.optionGroups.isEmpty)
            SizedBox(
              height: 34,
              child: QuantityControl(
                quantity: quantity,
                maximum: item.maxStock,
                onChanged: onQuantityChanged,
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
            child: FilledButton(
              onPressed: isAdding || item.maxStock < 1 ? null : onAdd,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: const Size.fromHeight(34),
              ),
              child: isAdding
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(tr("Add to Cart"), maxLines: 1),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartSummaryBar extends StatelessWidget {
  const _CartSummaryBar({required this.cart});

  final Cart cart;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final summary = trFormat(
      cart.itemCount == 1
          ? "In Cart\n{p0} item • {p1}"
          : "In Cart\n{p0} items • {p1}",
      [displayNumber(cart.itemCount), formatMmk(cart.subtotal)],
    ).split('\n');
    final images = cart.items
        .map((line) => line.imageUrl)
        .where((url) => url.isNotEmpty)
        .take(3)
        .toList();
    return Material(
      elevation: 3,
      color: DsfColors.surface,
      child: ClipRect(
        child: Stack(
          children: [
            if (images.isNotEmpty)
              Positioned.fill(
                child: ExcludeSemantics(
                  child: IgnorePointer(
                    child: ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(
                        sigmaX: 18,
                        sigmaY: 18,
                        tileMode: ui.TileMode.mirror,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final url in images)
                            Expanded(
                              child: ItemImage(url: url),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (images.isNotEmpty)
              Positioned.fill(
                child: ColoredBox(
                  color: DsfColors.surface.withValues(alpha: 0.84),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DsfSpacing.lg,
                vertical: DsfSpacing.sm,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) => Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            summary.first,
                            style: const TextStyle(
                              color: DsfColors.text,
                              fontSize: DsfTypography.label,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            summary.last,
                            style: const TextStyle(
                              color: DsfColors.text,
                              fontSize: DsfTypography.caption,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: DsfSpacing.sm),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth * 0.44,
                      ),
                      child: FilledButton(
                        onPressed: () => PageLinks.open(context, '/cart'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DsfSpacing.md,
                            vertical: DsfSpacing.sm,
                          ),
                          minimumSize: const Size(0, 48),
                        ),
                        child: Text(
                          tr('View Cart'),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryLabel extends StatelessWidget {
  const _CategoryLabel({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final ValueChanged<BuildContext> onTap;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onTap(context),
      showCheckmark: false,
      shape: const StadiumBorder(),
      selectedColor: DsfColors.primary,
      backgroundColor: DsfColors.surface,
      side: BorderSide(color: selected ? DsfColors.primary : DsfColors.border),
      labelStyle: TextStyle(
        color: selected ? Colors.white : DsfColors.text,
        fontSize: DsfTypography.label,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
      label: Text(tr(label)),
    );
  }
}
