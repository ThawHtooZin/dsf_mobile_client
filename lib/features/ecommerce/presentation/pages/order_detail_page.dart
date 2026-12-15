import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/commerce_models.dart';
import '../../ecommerce_dependencies.dart';
import '../providers/ecommerce_providers.dart';
import '../widgets/ecommerce_widgets.dart';

class OrderDetailPage extends ConsumerWidget {
  const OrderDetailPage({required this.orderId, super.key});

  final int orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderState = ref.watch(shopOrderProvider(orderId));
    return EcommerceScaffold(
      title: 'Order Detail',
      backLocation: '/orders',
      body: orderState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => CommerceErrorPanel(
          error: error,
          onRetry: () => ref.invalidate(shopOrderProvider(orderId)),
        ),
        data: (order) => _OrderDetailContent(order: order),
      ),
    );
  }
}

class _OrderDetailContent extends ConsumerWidget {
  const _OrderDetailContent({required this.order});

  final ShopOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payment = order.payments.isEmpty ? null : order.payments.last;
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(shopOrderProvider(order.id));
        await ref.read(shopOrderProvider(order.id).future);
      },
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Order Number\n${order.orderNumber}'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Expanded(child: Text('Order Status')),
                      Flexible(
                        child: Text(
                          order.statusLabel,
                          textAlign: TextAlign.end,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  if (payment != null) ...[
                    const SizedBox(height: 6),
                    Text('Payment Status: ${payment.status}'),
                  ],
                ],
              ),
            ),
          ),
          if (order.rejectionReason != null || payment?.rejectionReason != null)
            Card(
              color: const Color(0xFFFFF3F3),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Payment Rejection Reason\n${order.rejectionReason ?? payment?.rejectionReason}',
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'ITEMS',
                    style: TextStyle(
                      color: Color(0xFF126B36),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  for (final item in order.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${item.name}${item.optionValues.isEmpty ? '' : '\n${formatOptions(item.optionValues)}'}\n${formatMmk(item.unitPrice)} × ${item.quantity}',
                            ),
                          ),
                          Flexible(
                            child: Text(
                              formatMmk(item.subtotal),
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const Divider(),
                  Row(
                    children: [
                      const Expanded(child: Text('Total')),
                      Flexible(
                        child: Text(
                          formatMmk(order.totalAmount),
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            color: Color(0xFF126B36),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'DELIVERY DETAILS',
                    style: TextStyle(
                      color: Color(0xFF126B36),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  _DetailRow(label: 'Name', value: order.deliveryName),
                  _DetailRow(label: 'Phone', value: order.phone),
                  _DetailRow(label: 'Township', value: order.township),
                  _DetailRow(label: 'Address', value: order.address),
                ],
              ),
            ),
          ),
          if (payment != null && payment.slipUrl != null)
            OutlinedButton.icon(
              onPressed: () => _viewSlip(context, ref, order.id, payment),
              icon: const Icon(Icons.receipt_long_outlined),
              label: const Text('View Payment Slip'),
            ),
          if (order.canResubmitPayment)
            FilledButton(
              onPressed: () => context.push('/payment/${order.id}'),
              child: const Text('Resubmit Payment Slip'),
            ),
          if (order.canCancel)
            OutlinedButton(
              onPressed: () => _cancel(context, ref),
              child: const Text('Cancel Order'),
            ),
        ],
      ),
    );
  }

  Future<void> _viewSlip(
    BuildContext context,
    WidgetRef ref,
    int orderId,
    OrderPayment payment,
  ) async {
    Future<Uint8List>? future;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Payment Slip'),
        content: FutureBuilder<Uint8List>(
          future: future ??= ref
              .read(ecommerceRepositoryProvider)
              .getPaymentSlip(orderId, payment.id),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text(commerceErrorMessage(snapshot.error!));
            }
            if (!snapshot.hasData) {
              return const SizedBox(
                height: 160,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return Image.memory(snapshot.data!, fit: BoxFit.contain);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel order?'),
        content: Text('Cancel ${order.orderNumber}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep Order'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel Order'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }

    try {
      await ref.read(ecommerceRepositoryProvider).cancelOrder(order.id);
      if (!context.mounted) {
        return;
      }
      ref.invalidate(shopOrderProvider(order.id));
      ref.invalidate(ordersPageProvider(1));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Order cancelled.')));
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ref.invalidate(shopOrderProvider(order.id));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(commerceErrorMessage(error))));
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 72, child: Text(label)),
          Expanded(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}
