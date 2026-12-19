import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The two main destinations share a stack entry and keep their own state.
abstract final class MainTabs {
  static const homePath = '/home';
  static const shopPath = '/shop';

  static void home(BuildContext context) => context.go(homePath);
  static void shop(BuildContext context) => context.go(shopPath);
}

/// Keeps both branch navigators alive while sliding between the main tabs.
class MainTabShell extends StatefulWidget {
  const MainTabShell({
    required this.navigationShell,
    required this.children,
    super.key,
  });

  final StatefulNavigationShell navigationShell;
  final List<Widget> children;

  @override
  State<MainTabShell> createState() => _MainTabShellState();
}

class _MainTabShellState extends State<MainTabShell> {
  late final PageController _controller = PageController(
    initialPage: widget.navigationShell.currentIndex,
  );

  @override
  void didUpdateWidget(covariant MainTabShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    final index = widget.navigationShell.currentIndex;
    if (index == oldWidget.navigationShell.currentIndex ||
        !_controller.hasClients) {
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(index);
    } else {
      unawaited(
        _controller.animateToPage(
          index,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isShop = widget.navigationShell.currentIndex == 1;
    return PopScope(
      canPop: !isShop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isShop) {
          widget.navigationShell.goBranch(0, initialLocation: true);
        }
      },
      child: PageView(
        controller: _controller,
        // The tab buttons and TabSwipeRegion select the route first.
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (var index = 0; index < widget.children.length; index++)
            _KeepTabAlive(
              child: TickerMode(
                enabled: index == widget.navigationShell.currentIndex,
                child: widget.children[index],
              ),
            ),
        ],
      ),
    );
  }
}

class _KeepTabAlive extends StatefulWidget {
  const _KeepTabAlive({required this.child});

  final Widget child;

  @override
  State<_KeepTabAlive> createState() => _KeepTabAliveState();
}

class _KeepTabAliveState extends State<_KeepTabAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
