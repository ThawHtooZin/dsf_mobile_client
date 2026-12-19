import 'package:dhamma_school_foundation/core/navigation/page_links.dart';
import 'package:dhamma_school_foundation/core/network/loading_deadline.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/commerce_models.dart';
import '../../ecommerce_dependencies.dart';
import '../providers/ecommerce_providers.dart';
import '../widgets/ecommerce_widgets.dart';

class OrderDetailPage extends ConsumerWidget {
  const OrderDetailPage({required this.orderId, super.key});

  final int orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    watchLocale(context);
    final orderState = ref.watch(shopOrderProvider(orderId));
    return EcommerceScaffold(
      title: tr("Order Detail"),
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
    watchLocale(context);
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
                  Text(trFormat("Order Number\n{p0}", [order.orderNumber])),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: Text(tr("Order Status"))),
                      Flexible(
                        child: Text(
                          tr(order.statusLabel),
                          textAlign: TextAlign.end,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  if (payment != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      trFormat("Payment Status: {p0}", [
                        commerceStatusText(payment.status),
                      ]),
                    ),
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
                  trFormat("Payment Rejection Reason\n{p0}", [
                    order.rejectionReason ?? payment?.rejectionReason,
                  ]),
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
                  Text(
                    tr("ITEMS"),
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
                      Expanded(child: Text(tr("Total"))),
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
                  Text(
                    tr("DELIVERY DETAILS"),
                    style: TextStyle(
                      color: Color(0xFF126B36),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  _DetailRow(label: tr("Name"), value: order.deliveryName),
                  _DetailRow(label: tr("Phone"), value: order.phone),
                  _DetailRow(label: tr("Township"), value: order.township),
                  _DetailRow(label: tr("Address"), value: order.address),
                ],
              ),
            ),
          ),
          if (payment != null && payment.slipUrl != null)
            OutlinedButton.icon(
              onPressed: () => _viewSlip(context, ref, order.id, payment),
              icon: const Icon(Icons.receipt_long_outlined),
              label: Text(tr("View Payment Slip")),
            ),
          if (order.canSubmitPayment)
            FilledButton(
              onPressed: () => PageLinks.open(context, '/payment/${order.id}'),
              child: Text(
                order.canResubmitPayment
                    ? tr("Resubmit Payment Slip")
                    : tr("Submit Payment Slip"),
              ),
            ),
          if (order.canCancel)
            OutlinedButton(
              onPressed: () => _cancel(context, ref),
              child: Text(tr("Cancel Order")),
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
        title: Text(tr("Payment Slip")),
        content: FutureBuilder<Uint8List>(
          future: future ??= withLoadingDeadline(
            () => ref
                .read(ecommerceRepositoryProvider)
                .getPaymentSlip(orderId, payment.id),
          ),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text(tr(commerceErrorMessage(snapshot.error!)));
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
            child: Text(tr("Close")),
          ),
        ],
      ),
    );
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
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
    if (confirmed != true || !context.mounted) {
      return;
    }

    try {
      await withLoadingDeadline(
        () => ref.read(ecommerceRepositoryProvider).cancelOrder(order.id),
      );
      if (!context.mounted) {
        return;
      }
      ref.invalidate(shopOrderProvider(order.id));
      ref.invalidate(ordersPageProvider(1));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr("Order cancelled."))));
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ref.invalidate(shopOrderProvider(order.id));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr(commerceErrorMessage(error)))));
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final labelText = tr(label);
          final painter = TextPainter(
            text: TextSpan(
              text: labelText,
              style: DefaultTextStyle.of(context).style,
            ),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout();
          final labelWidth = painter.width > 72 ? painter.width : 72.0;
          painter.dispose();
          if (labelWidth + 12 + 96 > constraints.maxWidth) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(labelText), Text(value)],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: labelWidth, child: Text(labelText)),
              const SizedBox(width: 12),
              Expanded(child: Text(value, textAlign: TextAlign.end)),
            ],
          );
        },
      ),
    );
  }
}
