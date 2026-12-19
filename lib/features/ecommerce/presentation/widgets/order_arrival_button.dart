import 'dart:async';

import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../providers/order_arrival_provider.dart';

class OrderArrivalButton extends ConsumerWidget {
  const OrderArrivalButton({
    required this.onOpenOrders,
    required this.onOpenOrder,
    super.key,
  });

  final VoidCallback onOpenOrders;
  final ValueChanged<int> onOpenOrder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    watchLocale(context);
    final arrival = ref.watch(orderArrivalProvider);
    void dismiss() {
      if (arrival != null) {
        ref.read(orderArrivalProvider.notifier).dismiss(arrival.sequence);
      }
    }

    return _OrderArrivalButton(
      arrival: arrival,
      onOpenOrders: () {
        dismiss();
        onOpenOrders();
      },
      onOpenOrder: () {
        if (arrival == null) return;
        dismiss();
        onOpenOrder(arrival.orderId);
      },
      onFinished: dismiss,
    );
  }
}

class _OrderArrivalButton extends StatefulWidget {
  const _OrderArrivalButton({
    required this.arrival,
    required this.onOpenOrders,
    required this.onOpenOrder,
    required this.onFinished,
  });

  final OrderArrival? arrival;
  final VoidCallback onOpenOrders;
  final VoidCallback onOpenOrder;
  final VoidCallback onFinished;

  @override
  State<_OrderArrivalButton> createState() => _OrderArrivalButtonState();
}

class _OrderArrivalButtonState extends State<_OrderArrivalButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flight =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 500),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed) widget.onFinished();
      });
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(covariant _OrderArrivalButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.arrival?.sequence != widget.arrival?.sequence) _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    _flight.reset();
    if (widget.arrival == null) return;
    _timer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        widget.onFinished();
      } else {
        _flight.forward();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _flight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.arrival != null)
          AnimatedBuilder(
            animation: _flight,
            builder: (context, child) {
              final progress = Curves.easeInCubic.transform(_flight.value);
              return FractionalTranslation(
                translation: Offset(progress * 0.9, 0),
                child: Transform.scale(
                  scale: 1 - progress * 0.8,
                  child: Opacity(opacity: 1 - progress, child: child),
                ),
              );
            },
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onOpenOrder,
                borderRadius: BorderRadius.circular(DsfRadii.pill),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(DsfRadii.pill),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: DsfSpacing.sm,
                          vertical: DsfSpacing.xs,
                        ),
                        child: Text(
                          tr('+1 order'),
                          style: const TextStyle(
                            color: DsfColors.primary,
                            fontSize: DsfTypography.caption,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        IconButton(
          tooltip: tr('Orders'),
          onPressed: widget.onOpenOrders,
          icon: const Icon(Icons.receipt_long_outlined),
        ),
      ],
    );
  }
}
