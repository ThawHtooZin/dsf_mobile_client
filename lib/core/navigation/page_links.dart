import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'main_tab_shell.dart';

/// Opens an internal page above the current one so Back returns to it.
abstract final class PageLinks {
  static Future<T?> open<T>(
    BuildContext context,
    String location, {
    Object? extra,
  }) {
    final uri = Uri.tryParse(location);
    if (uri == null ||
        uri.hasScheme ||
        uri.hasAuthority ||
        !uri.path.startsWith('/')) {
      return Future.value(null);
    }
    if (location == MainTabs.homePath || location == MainTabs.shopPath) {
      context.go(location);
      return Future.value(null);
    }
    return context.push<T>(location, extra: extra);
  }
}
