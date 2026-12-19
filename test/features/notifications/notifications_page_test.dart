import 'package:dhamma_school_foundation/app/dsf_app.dart';
import 'package:dhamma_school_foundation/core/startup/landing_launch.dart';
import 'package:dhamma_school_foundation/features/auth/presentation/pages/sign_in_page.dart';
import 'package:dhamma_school_foundation/features/ecommerce/ecommerce_dependencies.dart';
import 'package:dhamma_school_foundation/features/home/presentation/pages/home_page.dart';
import 'package:dhamma_school_foundation/features/notifications/presentation/providers/notification_provider.dart';
import 'package:dhamma_school_foundation/features/public_content/public_content_dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:dhamma_school_foundation/features/auth/domain/entities/auth_user.dart';
import 'package:dhamma_school_foundation/features/auth/presentation/providers/auth_state_provider.dart';
import 'package:dhamma_school_foundation/features/notifications/presentation/pages/notifications_page.dart';

import '../ecommerce/ecommerce_test_support.dart';
import '../public_content/training_test_support.dart';

class GuestNoticeAuth extends AuthStateController {
  @override
  Future<AuthUser?> build() async => null;
}

void main() {
  testWidgets(
    'guest bell opens sign-in and returns to notifications after login',
    (tester) async {
      await _pumpApp(tester);
      final bell = find.byIcon(Icons.notifications_none_outlined);
      await tester.tap(bell);
      await tester.pumpAndSettle();
      expect(find.byType(SignInPage), findsOneWidget);
      expect(
        GoRouterState.of(
          tester.element(find.byType(SignInPage)),
        ).uri.queryParameters['next'],
        '/notifications',
      );

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(HomePage), findsOneWidget);
      await tester.tap(bell);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('sign-in-email-field')),
        'member@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('sign-in-password-field')),
        'password123',
      );
      await tester.tap(find.byKey(const ValueKey('sign-in-submit-button')));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsPage), findsOneWidget);
    },
  );

  testWidgets('signed-in users open notifications directly', (tester) async {
    await _pumpApp(tester, user: _member);
    await tester.tap(find.byIcon(Icons.notifications_none_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsPage), findsOneWidget);
    expect(find.byType(SignInPage), findsNothing);
  });

  testWidgets('guest notification links require sign-in', (tester) async {
    await _pumpApp(tester, location: '/notifications/notice-123');
    expect(find.byType(SignInPage), findsOneWidget);
    expect(
      GoRouterState.of(
        tester.element(find.byType(SignInPage)),
      ).uri.queryParameters['next'],
      '/notifications/notice-123',
    );
  });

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

const _member = AuthUser(id: 1, name: 'Member', email: 'member@example.com');

class _NoticeAuth extends AuthStateController {
  _NoticeAuth(this.user);
  final AuthUser? user;

  @override
  Future<AuthUser?> build() async => user;

  @override
  Future<void> signIn({required String email, required String password}) async {
    state = const AsyncData(_member);
  }
}

class _NoticeInbox extends NotificationInboxController {
  @override
  NotificationInboxState build() => NotificationInboxState(
    userId: ref.watch(authStateProvider).asData?.value?.id,
  );

  @override
  Future<void> refresh() async {}
}

Future<void> _pumpApp(
  WidgetTester tester, {
  AuthUser? user,
  String location = '/home',
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        initialLocationProvider.overrideWithValue(location),
        authStateProvider.overrideWith(() => _NoticeAuth(user)),
        notificationInboxProvider.overrideWith(_NoticeInbox.new),
        ecommerceRepositoryProvider.overrideWithValue(
          FakeEcommerceRepository(),
        ),
        publicContentRepositoryProvider.overrideWithValue(
          FakeTrainingRepository(),
        ),
      ],
      child: const DsfApp(),
    ),
  );
  await tester.pumpAndSettle();
}
