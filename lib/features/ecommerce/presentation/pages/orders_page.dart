import 'package:dhamma_school_foundation/core/theme/dsf_theme.dart';
import 'package:dhamma_school_foundation/core/navigation/page_links.dart';
import 'package:dhamma_school_foundation/core/navigation/main_tab_shell.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/commerce_models.dart';
import '../../ecommerce_dependencies.dart';
import '../providers/ecommerce_providers.dart';
import '../widgets/ecommerce_widgets.dart';

class OrdersPage extends ConsumerStatefulWidget {
  const OrdersPage({super.key});

  @override
  ConsumerState<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends ConsumerState<OrdersPage> {
  final _additionalOrders = <ShopOrder>[];
  bool _loadingMore = false;
  int _nextPage = 2;
  int? _lastPage;
  String? _loadMoreError;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final firstPage = ref.watch(ordersPageProvider(1));
    return EcommerceScaffold(
      title: tr("Orders"),
      actions: [
        TextButton(
          onPressed: () => MainTabs.shop(context),
          child: Text(tr("Shop"), style: TextStyle(color: Colors.white)),
        ),
      ],
      body: firstPage.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => CommerceErrorPanel(
          error: error,
          onRetry: () => ref.invalidate(ordersPageProvider(1)),
        ),
        data: (page) {
          final orders = [...page.orders, ..._additionalOrders];
          final lastPage = _lastPage ?? page.lastPage;
          if (orders.isEmpty) {
            return CommerceEmptyPanel(
              title: tr("No orders yet"),
              message: tr("Your orders will appear here after checkout."),
              action: FilledButton(
                onPressed: () => MainTabs.shop(context),
                child: Text(tr("Browse Shop")),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              key: const ValueKey('orders-list'),
              padding: const EdgeInsets.all(12),
              itemCount: orders.length + (_nextPage <= lastPage ? 1 : 0),
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                if (index >= orders.length) {
                  return _loadMoreButton(_nextPage);
                }
                return _OrderCard(
                  order: orders[index],
                  onOpen: () =>
                      PageLinks.open(context, '/orders/${orders[index].id}'),
                  onCancel: orders[index].canCancel
                      ? () => _cancel(orders[index])
                      : null,
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _loadMoreButton(int page) {
    return Column(
      children: [
        if (_loadMoreError case final error?)
          Text(tr(error), style: const TextStyle(color: Colors.red)),
        OutlinedButton(
          onPressed: _loadingMore ? null : () => _loadMore(page),
          child: _loadingMore
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(tr("Load More")),
        ),
      ],
    );
  }

  Future<void> _refresh() async {
    setState(() {
      _additionalOrders.clear();
      _nextPage = 2;
      _lastPage = null;
      _loadMoreError = null;
    });
    ref.invalidate(ordersPageProvider(1));
    await ref.read(ordersPageProvider(1).future);
  }

  Future<void> _loadMore(int pageNumber) async {
    setState(() {
      _loadingMore = true;
      _loadMoreError = null;
    });
    try {
      final page = await ref
          .read(ecommerceRepositoryProvider)
          .getOrders(pageNumber);
      if (mounted) {
        setState(() {
          _additionalOrders.addAll(page.orders);
          _lastPage = page.lastPage;
          _nextPage = pageNumber + 1;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _loadMoreError = commerceErrorMessage(error));
      }
    } finally {
      if (mounted) {
        setState(() => _loadingMore = false);
      }
    }
  }

  Future<void> _cancel(ShopOrder order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr("Cancel order?")),
        content: Text(trFormat("Cancel {p0}?", [order.orderNumber])),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr("Keep Order")),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr("Cancel Order")),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }

    try {
      await ref.read(ecommerceRepositoryProvider).cancelOrder(order.id);
      if (!mounted) {
        return;
      }
      ref.invalidate(ordersPageProvider(1));
      ref.invalidate(shopOrderProvider(order.id));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr("Order cancelled."))));
    } catch (error) {
      if (!mounted) {
        return;
      }
      ref.invalidate(ordersPageProvider(1));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr(commerceErrorMessage(error)))));
    }
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.onOpen,
    required this.onCancel,
  });

  final ShopOrder order;
  final VoidCallback onOpen;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final itemSummary = order.items
        .take(2)
        .map((item) => '${item.name} (×${item.quantity})')
        .join(', ');
    final date = order.createdAt == null
        ? ''
        : MaterialLocalizations.of(
            context,
          ).formatMediumDate(order.createdAt!.toLocal());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  order.orderNumber,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                _StatusLabel(status: order.status, label: order.statusLabel),
              ],
            ),
            const SizedBox(height: 3),
            Text(date),
            if (itemSummary.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(itemSummary, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 4,
              children: [
                Text(
                  formatMmk(order.totalAmount),
                  style: const TextStyle(
                    color: Color(0xFF126B36),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (onCancel != null)
                  OutlinedButton(
                    onPressed: onCancel,
                    child: Text(tr("Cancel")),
                  ),
                FilledButton(onPressed: onOpen, child: Text(tr("Open Order"))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.status, required this.label});

  final String status;
  final String label;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final color = status == 'payment_rejected'
        ? Colors.red
        : status == 'delivered'
        ? Colors.teal
        : const Color(0xFF126B36);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        tr(label),
        style: TextStyle(color: color, fontSize: DsfTypography.smallLabel),
      ),
    );
  }
}
