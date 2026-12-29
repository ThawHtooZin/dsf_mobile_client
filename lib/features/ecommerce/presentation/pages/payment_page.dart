import 'dart:async';

import 'package:dhamma_school_foundation/core/network/loading_deadline.dart';
import 'package:dhamma_school_foundation/core/theme/dsf_theme.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/commerce_models.dart';
import '../../domain/failures/commerce_failure.dart';
import '../../ecommerce_dependencies.dart';
import '../providers/ecommerce_providers.dart';
import '../providers/order_arrival_provider.dart';
import '../widgets/ecommerce_widgets.dart';
import '../widgets/payment_slip_picker.dart';

class PaymentPage extends ConsumerStatefulWidget {
  const PaymentPage({required this.orderId, super.key});

  final int orderId;

  @override
  ConsumerState<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> {
  PaymentMethod? _selectedMethod;
  SelectedPaymentSlip? _selectedSlip;
  bool _isPicking = false;
  bool _isSubmitting = false;
  bool _submissionUnconfirmed = false;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final orderState = ref.watch(shopOrderProvider(widget.orderId));
    final methodsState = ref.watch(paymentMethodsProvider);

    return EcommerceScaffold(
      title: tr("Payment methods"),
      body: orderState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            CommerceErrorPanel(error: error, onRetry: _retry),
        data: (order) => methodsState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) =>
              CommerceErrorPanel(error: error, onRetry: _retry),
          data: (methods) => _buildPayment(order, methods),
        ),
      ),
    );
  }

  Widget _buildPayment(ShopOrder order, List<PaymentMethod> methods) {
    final canSubmit = order.canSubmitPayment;
    final latestPaymentReason = order.payments.isEmpty
        ? null
        : order.payments.last.rejectionReason;
    if (methods.isEmpty) {
      return CommerceEmptyPanel(
        title: tr("No payment methods"),
        message: tr("Payment accounts are not available right now."),
        action: TextButton(
          onPressed: () => context.go('/orders'),
          child: Text(tr("Return to Orders")),
        ),
      );
    }
    final selectedMethod = _selectedMethod ?? methods.first;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${order.orderNumber} • ${formatMmk(order.totalAmount)}',
                  ),
                ),
                _StatusBadge(label: tr(order.statusLabel)),
              ],
            ),
          ),
        ),
        if (order.canResubmitPayment) ...[
          const SizedBox(height: 8),
          _NoticeCard(
            color: Colors.red,
            title: tr("Payment rejected"),
            message:
                order.rejectionReason ??
                latestPaymentReason ??
                tr("Please review your payment slip and submit a replacement."),
          ),
        ],
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tr("SELECT PAYMENT ACCOUNT"),
                  style: TextStyle(
                    color: Color(0xFF126B36),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                RadioGroup<PaymentMethod>(
                  groupValue: selectedMethod,
                  onChanged: (value) => setState(() {
                    _selectedMethod = value;
                    _errorMessage = null;
                  }),
                  child: Column(
                    children: [
                      for (final method in methods)
                        RadioListTile<PaymentMethod>(
                          key: ValueKey('payment-method-${method.id}'),
                          value: method,
                          title: Text(method.accountName),
                          subtitle: Text(
                            '${method.name} • ${method.accountNumber}',
                          ),
                          dense: true,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tr("PAYMENT INSTRUCTIONS"),
                  style: TextStyle(
                    color: Color(0xFF126B36),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                if (selectedMethod.instructions.trim().isNotEmpty) ...[
                  Text(selectedMethod.instructions),
                  const SizedBox(height: 8),
                ],
                Text(
                  trFormat("Transfer {p0} to the selected account.", [
                    formatMmk(order.totalAmount),
                  ]),
                ),
                Text(
                  trFormat("Include order number {p0} in the transfer note.", [
                    order.orderNumber,
                  ]),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tr("UPLOAD PAYMENT SLIP"),
                  style: TextStyle(
                    color: Color(0xFF126B36),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _isPicking || !canSubmit ? null : _pickSlip,
                  icon: _isPicking
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.upload_file),
                  label: Text(
                    _selectedSlip == null
                        ? tr("Choose Slip Image (JPG, PNG, up to 5 MB)")
                        : tr("Choose another image"),
                  ),
                ),
                if (_selectedSlip != null) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      _selectedSlip!.bytes,
                      height: 180,
                      fit: BoxFit.contain,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${_selectedSlip!.fileName} • ${(_selectedSlip!.bytes.length / 1024).ceil()} KB',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _selectedSlip = null),
                        child: Text(tr("Remove")),
                      ),
                    ],
                  ),
                ],
                if (_errorMessage case final message?) ...[
                  const SizedBox(height: 6),
                  Text(tr(message), style: const TextStyle(color: Colors.red)),
                ],
                if (order.status == 'payment_submitted')
                  Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      tr("Your payment is submitted and pending review."),
                    ),
                  ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed:
                      !canSubmit ||
                          _isSubmitting ||
                          _submissionUnconfirmed ||
                          _selectedSlip == null
                      ? null
                      : () => _submit(order),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(tr("Submit Payment Slip")),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickSlip() async {
    setState(() {
      _isPicking = true;
      _errorMessage = null;
    });
    try {
      final slip = await ref.read(paymentSlipPickerProvider).pickImage();
      if (slip == null || !mounted) {
        return;
      }
      final extension = slip.fileName.split('.').last.toLowerCase();
      const allowedExtensions = {'jpg', 'jpeg', 'png'};
      if (!allowedExtensions.contains(extension)) {
        setState(() => _errorMessage = 'Choose a JPG or PNG image.');
        return;
      }
      if (slip.bytes.isEmpty || slip.bytes.length > 5120 * 1024) {
        setState(() => _errorMessage = 'The image must be smaller than 5 MB.');
        return;
      }
      setState(() => _selectedSlip = slip);
    } on PlatformException {
      if (mounted) {
        setState(() => _errorMessage = 'Unable to open the image picker.');
      }
    } catch (error) {
      if (mounted) {
        setState(() => _errorMessage = commerceErrorMessage(error));
      }
    } finally {
      if (mounted) {
        setState(() => _isPicking = false);
      }
    }
  }

  Future<void> _submit(ShopOrder order) async {
    if (_submissionUnconfirmed) return;
    final slip = _selectedSlip;
    if (slip == null) {
      setState(() => _errorMessage = 'Choose a payment slip image first.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      await withLoadingDeadline(() async {
        await ref
            .read(ecommerceRepositoryProvider)
            .submitPayment(
              orderId: order.id,
              paymentMethodId:
                  (_selectedMethod ??
                          (await ref.read(paymentMethodsProvider.future)).first)
                      .id,
              amount: order.totalAmount,
              slipBytes: slip.bytes,
              fileName: slip.fileName,
            );
      });
      if (!mounted) {
        return;
      }
      final arrivals = ref.read(orderArrivalProvider.notifier);
      ref.invalidate(shopOrderProvider(order.id));
      ref.invalidate(ordersPageProvider(1));
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(tr('Your payment is submitted and pending review.')),
          ),
        );
      context.go('/shop');
      if (!order.canResubmitPayment) arrivals.show(order.id);
    } catch (error) {
      if (mounted) {
        setState(() {
          _submissionUnconfirmed =
              error is TimeoutException ||
              (error is CommerceFailure && error.statusCode == null);
          _errorMessage = _submissionUnconfirmed
              ? TranslationRuntime.messages.checkOrdersBeforeSubmittingAgain
              : commerceErrorMessage(error);
        });
        ref.invalidate(shopOrderProvider(order.id));
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _retry() {
    ref.invalidate(shopOrderProvider(widget.orderId));
    ref.invalidate(paymentMethodsProvider);
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF126B36)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          tr(label),
          style: const TextStyle(fontSize: DsfTypography.caption),
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.color,
    required this.title,
    required this.message,
  });

  final Color color;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(title),
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(tr(message)),
          ],
        ),
      ),
    );
  }
}
