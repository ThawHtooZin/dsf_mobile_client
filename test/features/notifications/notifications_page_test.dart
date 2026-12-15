import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:dsf_mobile_client/features/auth/domain/entities/auth_user.dart';
import 'package:dsf_mobile_client/features/auth/presentation/providers/auth_state_provider.dart';
import 'package:dsf_mobile_client/features/notifications/presentation/pages/notifications_page.dart';

class GuestNoticeAuth extends AuthStateController {
  @override
  Future<AuthUser?> build() async => null;
}

void main() {
  testWidgets('guest inbox offers sign-in without a language switch', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authStateProvider.overrideWith(GuestNoticeAuth.new)],
        child: const MaterialApp(home: NotificationsPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('အသိပေးချက်များကြည့်ရန် အကောင့်ဝင်ပါ'), findsOneWidget);
    expect(find.text('EN'), findsNothing);
  });

  testWidgets('narrow guest inbox returns to notifications after sign-in', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      initialLocation: '/notifications',
      routes: [
        GoRoute(
          path: '/notifications',
          builder: (_, _) => const NotificationsPage(),
        ),
        GoRoute(
          path: '/sign-in',
          builder: (_, state) =>
              Scaffold(body: Text(state.uri.queryParameters['next'] ?? '')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authStateProvider.overrideWith(GuestNoticeAuth.new)],
        child: MaterialApp.router(
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.4)),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.text('/notifications'), findsOneWidget);
  });
}
