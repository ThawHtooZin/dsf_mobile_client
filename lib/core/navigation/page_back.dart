import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../localization/translations.dart';

/// Shared behavior for toolbar and system Back on pages with a fallback.
abstract final class PageBack {
  static void go(BuildContext context, String fallback) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(fallback);
    }
  }
}

class PageBackButton extends StatelessWidget {
  const PageBackButton({required this.fallback, super.key});

  final String fallback;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tr('Back'),
    onPressed: () => PageBack.go(context, fallback),
    icon: const Icon(Icons.arrow_back),
  );
}

class PageBackScope extends StatelessWidget {
  const PageBackScope({required this.fallback, required this.child, super.key});

  final String fallback;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isFirstRoute = ModalRoute.of(context)?.isFirst ?? false;
    return PopScope(
      canPop: !isFirstRoute,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isFirstRoute) PageBack.go(context, fallback);
      },
      child: child,
    );
  }
}
