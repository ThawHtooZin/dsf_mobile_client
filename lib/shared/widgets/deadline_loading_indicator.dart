import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/network/loading_deadline.dart';

/// Stops showing a spinner when an image provider does not return in time.
class DeadlineLoadingIndicator extends StatefulWidget {
  const DeadlineLoadingIndicator({super.key});

  @override
  State<DeadlineLoadingIndicator> createState() =>
      _DeadlineLoadingIndicatorState();
}

class _DeadlineLoadingIndicatorState extends State<DeadlineLoadingIndicator> {
  late final Timer _timer;
  bool _expired = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(loadingDeadline, () {
      if (mounted) setState(() => _expired = true);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
    child: _expired
        ? const Icon(Icons.image_not_supported_outlined)
        : const SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
  );
}
