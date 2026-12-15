import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/dsf_theme.dart';
import '../routing/app_router.dart';
import '../features/notifications/presentation/providers/notification_provider.dart';

class DsfApp extends ConsumerWidget {
  const DsfApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(notificationInboxProvider.select((state) => state.userId));
    return MaterialApp.router(
      title: 'Dhamma School Foundation',
      debugShowCheckedModeBanner: false,
      theme: DsfTheme.light,
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(textScaler: const TextScaler.linear(1.25)),
          child: child!,
        );
      },
    );
  }
}
