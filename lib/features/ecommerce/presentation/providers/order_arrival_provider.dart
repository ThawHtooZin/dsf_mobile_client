import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class OrderArrival {
  const OrderArrival(this.orderId, this.sequence);

  final int orderId;
  final int sequence;
}

final orderArrivalProvider =
    NotifierProvider<OrderArrivalController, OrderArrival?>(
      OrderArrivalController.new,
    );

class OrderArrivalController extends Notifier<OrderArrival?> {
  Timer? _expiry;
  int _sequence = 0;

  @override
  OrderArrival? build() {
    ref.onDispose(() => _expiry?.cancel());
    return null;
  }

  void show(int orderId) {
    _expiry?.cancel();
    final arrival = OrderArrival(orderId, ++_sequence);
    state = arrival;
    // Expire the notice even if the user leaves Shop before seeing it.
    _expiry = Timer(
      const Duration(seconds: 4),
      () => dismiss(arrival.sequence),
    );
  }

  void dismiss(int sequence) {
    if (state?.sequence != sequence) return;
    _expiry?.cancel();
    state = null;
  }
}
