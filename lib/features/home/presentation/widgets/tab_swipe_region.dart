import 'package:flutter/material.dart';

class TabSwipeRegion extends StatefulWidget {
  const TabSwipeRegion({
    required this.child,
    this.onSwipeLeft,
    this.onSwipeRight,
    super.key,
  });

  final Widget child;
  final VoidCallback? onSwipeLeft;
  final VoidCallback? onSwipeRight;

  @override
  State<TabSwipeRegion> createState() => _TabSwipeRegionState();
}

class _TabSwipeRegionState extends State<TabSwipeRegion> {
  double _dragDistance = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: (_) => _dragDistance = 0,
      onHorizontalDragUpdate: (details) => _dragDistance += details.delta.dx,
      onHorizontalDragEnd: (_) {
        final distance = _dragDistance;
        _dragDistance = 0;
        if (distance <= -72) {
          widget.onSwipeLeft?.call();
        } else if (distance >= 72) {
          widget.onSwipeRight?.call();
        }
      },
      child: widget.child,
    );
  }
}
