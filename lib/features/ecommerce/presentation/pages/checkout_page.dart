import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/commerce_models.dart';
import '../../domain/failures/commerce_failure.dart';
import '../../ecommerce_dependencies.dart';
import '../providers/ecommerce_providers.dart';
import '../widgets/ecommerce_widgets.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _deliveryName = TextEditingController();
  final _phone = TextEditingController();
  final _township = TextEditingController();
  final _address = TextEditingController();
  final _serverErrors = <String, String>{};
  bool _submitting = false;
  String? _submitError;

  @override
  void dispose() {
    _deliveryName.dispose();
    _phone.dispose();
    _township.dispose();
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartStateProvider);
    return EcommerceScaffold(
      title: 'Checkout',
      body: cartState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => CommerceErrorPanel(
          error: error,
          onRetry: () => ref.read(cartStateProvider.notifier).refresh(),
        ),
        data: (cart) => cart.items.isEmpty
            ? CommerceEmptyPanel(
                title: 'Your cart is empty',
                message: 'Add available items before checkout.',
                action: FilledButton(
                  onPressed: () => context.go('/shop'),
                  child: const Text('Go to Shop'),
                ),
              )
            : _buildForm(cart),
      ),
    );
  }

  Widget _buildForm(Cart cart) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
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
                  const SizedBox(height: 8),
                  _field(
                    label: 'Delivery Name',
                    keyName: 'delivery_name',
                    controller: _deliveryName,
                    maxLength: 255,
                  ),
                  _field(
                    label: 'Phone Number',
                    keyName: 'phone',
                    controller: _phone,
                    maxLength: 32,
                    keyboardType: TextInputType.phone,
                  ),
                  _field(
                    label: 'Township',
                    keyName: 'township',
                    controller: _township,
                    maxLength: 255,
                  ),
                  _field(
                    label: 'Delivery Address',
                    keyName: 'address',
                    controller: _address,
                    maxLength: 5000,
                    maxLines: 3,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'ORDER SUMMARY',
                    style: TextStyle(
                      color: Color(0xFF126B36),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final line in cart.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${line.name} × ${line.quantity}${line.optionValues.isEmpty ? '' : '\n${formatOptions(line.optionValues)}'}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(formatMmk(line.subtotal)),
                        ],
                      ),
                    ),
                  const Divider(),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    runSpacing: 4,
                    children: [
                      const Text('Total'),
                      Text(
                        formatMmk(cart.subtotal),
                        style: const TextStyle(
                          color: Color(0xFF126B36),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  if (_submitError case final error?) ...[
                    const SizedBox(height: 8),
                    Text(error, style: const TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: _submitting ? null : () => _submit(cart),
                    child: _submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text('Submit Order • ${formatMmk(cart.subtotal)}'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required String label,
    required String keyName,
    required TextEditingController controller,
    required int maxLength,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextFormField(
        key: ValueKey('checkout-$keyName'),
        controller: controller,
        maxLength: maxLength,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: '$label *',
          errorText: _serverErrors[keyName],
          counterText: '',
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        onChanged: (_) {
          if (_serverErrors.remove(keyName) != null || _submitError != null) {
            setState(() => _submitError = null);
          }
        },
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return '$label is required.';
          }
          if (value.length > maxLength) {
            return '$label must be $maxLength characters or fewer.';
          }
          return null;
        },
      ),
    );
  }

  Future<void> _submit(Cart cart) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (cart.items.isEmpty) {
      setState(() => _submitError = 'Your cart is empty.');
      return;
    }

    setState(() {
      _submitting = true;
      _submitError = null;
      _serverErrors.clear();
    });
    try {
      final order = await ref.read(ecommerceRepositoryProvider).checkout({
        'delivery_name': _deliveryName.text.trim(),
        'phone': _phone.text.trim(),
        'township': _township.text.trim(),
        'address': _address.text.trim(),
      });
      if (!mounted) {
        return;
      }
      await ref.read(cartStateProvider.notifier).refresh();
      if (mounted) {
        context.push('/payment/${order.id}');
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      if (error is CommerceFailure) {
        setState(() {
          for (final field in [
            'delivery_name',
            'phone',
            'township',
            'address',
          ]) {
            final message = error.firstFieldError(field);
            if (message != null) {
              _serverErrors[field] = message;
            }
          }
          _submitError = error.message;
        });
      } else {
        setState(() => _submitError = commerceErrorMessage(error));
      }
      await ref.read(cartStateProvider.notifier).refresh();
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }
}
