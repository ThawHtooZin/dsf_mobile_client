import 'package:dsf_mobile_client/app/dsf_app.dart';
import 'package:dsf_mobile_client/features/auth/auth_dependencies.dart';
import 'package:dsf_mobile_client/core/network/api_client.dart';
import 'package:dsf_mobile_client/features/auth/domain/entities/auth_user.dart';
import 'package:dsf_mobile_client/features/auth/domain/failures/auth_failure.dart';
import 'package:dsf_mobile_client/features/auth/domain/repositories/auth_repository.dart';
import 'package:dsf_mobile_client/features/more/presentation/models/more_menu_content.dart';
import 'package:dsf_mobile_client/features/more/presentation/pages/more_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/responsive_test_helpers.dart';

void main() {
  testWidgets('renders profile, three menu groups, and the badge', (
    tester,
  ) async {
    await _pumpMore(tester);

    expect(find.text('ဧည့်သည် အကောင့်'), findsOneWidget);
    expect(find.text('Dhamma School Member'), findsNothing);
    expect(find.byKey(const ValueKey('guest-sign-in-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('guest-register-button')), findsOneWidget);
    expect(find.text('LEARN'), findsOneWidget);
    expect(find.text('ACCOUNT'), findsOneWidget);
    expect(find.text('ABOUT DSF'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);

    for (final group in MoreMenuContent.preview.groups) {
      for (final item in group.items) {
        expect(
          find.byKey(ValueKey('more-item-${group.id}-${item.id}')),
          findsOneWidget,
        );
      }
    }

    expect(find.byTooltip('Back to Home'), findsOneWidget);
  });

  testWidgets('menu rows are inert and back returns to Home', (tester) async {
    await _pumpMore(tester);

    final item = MoreMenuContent.preview.groups.first.items.first;
    await tester.tap(
      find.byKey(ValueKey('more-item-learn-${item.id}')),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();

    expect(find.text('LEARN'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('more-back-button')));
    await tester.pumpAndSettle();

    expect(find.text('ဓမ္မစကူးလ်\nဖောင်ဒေးရှင်း(ဗဟိုရုံး)'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('home-bottom-navigation')),
      findsOneWidget,
    );
  });

  testWidgets('session lookup errors remain visible with guest actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_UnavailableRepository()),
        ],
        child: const MaterialApp(home: MorePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Authentication service is unavailable.'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('more-auth-retry-button')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('guest-sign-in-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('guest-register-button')), findsOneWidget);
  });

  testWidgets('configuration errors are shown without a provider crash', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiConfigProvider.overrideWith(
            (ref) => throw const FormatException(
              'API_BASE_URL must be configured as an HTTP(S) origin.',
            ),
          ),
        ],
        child: const MaterialApp(home: MorePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('API_BASE_URL'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('More remains usable in a narrow viewport with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_GuestRepository()),
        ],
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 800),
              textScaler: TextScaler.linear(1.5),
            ),
            child: const MorePage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ABOUT DSF'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('More fits phone widths and respects safe areas', (tester) async {
    addTearDown(() => resetResponsiveTestViewport(tester));

    for (final viewport in responsivePhoneViewports()) {
      setResponsiveTestViewport(tester, viewport);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(_GuestRepository()),
          ],
          child: MaterialApp(
            home: MediaQuery(
              data: responsiveMediaQueryData(viewport),
              child: const MorePage(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull, reason: 'Viewport: $viewport');
      expect(find.text('ABOUT DSF'), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const ValueKey('more-content-scroll'))).width,
        viewport.width,
      );

      final backButton = find.byKey(const ValueKey('more-back-button'));
      expect(tester.getSize(backButton).height, greaterThanOrEqualTo(48));
      expect(tester.getTopLeft(backButton).dy, greaterThanOrEqualTo(24));

      final signInButton = find.byKey(const ValueKey('guest-sign-in-button'));
      final registerButton = find.byKey(
        const ValueKey('guest-register-button'),
      );
      expect(tester.getSize(signInButton).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(registerButton).height, greaterThanOrEqualTo(48));
      expect(tester.getTopLeft(signInButton).dx, greaterThanOrEqualTo(0));
      expect(
        tester.getBottomRight(registerButton).dx,
        lessThanOrEqualTo(viewport.width),
      );
    }
  });
}

Future<void> _pumpMore(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(_GuestRepository())],
      child: const DsfApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('landing-continue')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('home-more-button')));
  await tester.pumpAndSettle();
}

class _GuestRepository implements AuthRepository {
  @override
  Future<AuthUser?> getCurrentUser() async => null;

  @override
  Future<AuthUser> login({required String email, required String password}) {
    throw UnimplementedError();
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {}
}

class _UnavailableRepository extends _GuestRepository {
  @override
  Future<AuthUser?> getCurrentUser() {
    return Future.error(
      const AuthFailure(message: 'Authentication service is unavailable.'),
    );
  }
}
