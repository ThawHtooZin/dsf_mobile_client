import 'package:dsf_mobile_client/app/dsf_app.dart';
import 'package:dsf_mobile_client/features/auth/auth_dependencies.dart';
import 'package:dsf_mobile_client/features/auth/presentation/pages/profile_page.dart';
import 'package:dsf_mobile_client/features/ecommerce/domain/entities/commerce_models.dart';
import 'package:dsf_mobile_client/core/network/api_client.dart';
import 'package:dsf_mobile_client/features/auth/domain/entities/auth_user.dart';
import 'package:dsf_mobile_client/features/auth/domain/failures/auth_failure.dart';
import 'package:dsf_mobile_client/features/auth/domain/repositories/auth_repository.dart';
import 'package:dsf_mobile_client/features/ecommerce/ecommerce_dependencies.dart';
import 'package:dsf_mobile_client/features/ecommerce/presentation/pages/shop_page.dart';
import 'package:dsf_mobile_client/features/ecommerce/presentation/providers/ecommerce_providers.dart';
import 'package:dsf_mobile_client/features/ecommerce/presentation/pages/item_detail_page.dart';
import 'package:dsf_mobile_client/features/more/presentation/models/more_menu_content.dart';
import 'package:dsf_mobile_client/features/more/presentation/pages/more_page.dart';
import 'package:dsf_mobile_client/features/more/presentation/widgets/more_menu_group.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/responsive_test_helpers.dart';
import '../ecommerce/ecommerce_test_support.dart';

void main() {
  testWidgets('signed-in account opens a read-only profile', (tester) async {
    final router = GoRouter(
      initialLocation: '/more',
      routes: [
        GoRoute(path: '/more', builder: (_, _) => const MorePage()),
        GoRoute(path: '/profile', builder: (_, _) => const ProfilePage()),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_MemberRepository()),
          cartStateProvider.overrideWith(
            () => TestCartStateController(const Cart.empty()),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('guest-sign-in-button')), findsNothing);
    expect(
      find.byKey(const ValueKey('more-item-account-sign-in')),
      findsNothing,
    );
    final profile = find.byKey(const ValueKey('more-item-account-profile'));
    await tester.ensureVisible(profile);
    await tester.tap(profile);
    await tester.pumpAndSettle();
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(find.text('Aung Aung'), findsOneWidget);
    expect(find.text('member@example.com'), findsOneWidget);
  });

  testWidgets('Training menu items open their destination routes', (
    tester,
  ) async {
    final trainingGroup = MoreMenuContent.preview.groups.firstWhere(
      (group) => group.id == 'training',
    );
    String? selectedRoute;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                MoreMenuGroupWidget(
                  group: trainingGroup,
                  onItemSelected: (item) {
                    setState(() => selectedRoute = item.routePath);
                  },
                ),
                Text(selectedRoute ?? 'No destination selected'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    for (final destination in [
      ('tot', 'ToT'),
      ('student-videos', 'Student Teaching Videos'),
      ('teacher-videos', 'Teacher Training Videos'),
    ]) {
      final item = find.text(destination.$2);
      final row = tester.widget<InkWell>(
        find.descendant(
          of: find.byKey(ValueKey('more-item-training-${destination.$1}')),
          matching: find.byType(InkWell),
        ),
      );
      expect(row.onTap, isNotNull);
      await tester.tap(item);
      await tester.pump();
      expect(
        selectedRoute,
        destination.$1 == 'tot'
            ? '/training/tot'
            : '/training/${destination.$1}',
      );
      expect(find.text(destination.$2), findsOneWidget);
    }
  });

  testWidgets('More Info shortcuts open their public list routes', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/more',
      routes: [
        GoRoute(path: '/more', builder: (_, _) => const MorePage()),
        GoRoute(
          path: '/announcements',
          builder: (_, _) =>
              const Scaffold(body: Text('Announcement list destination')),
        ),
        GoRoute(
          path: '/activities',
          builder: (_, _) =>
              const Scaffold(body: Text('Activity list destination')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_GuestRepository()),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    final announcements = find.byKey(
      const ValueKey('more-item-info-announcements'),
    );
    await tester.ensureVisible(announcements);
    await tester.tap(announcements);
    await tester.pumpAndSettle();
    expect(find.text('Announcement list destination'), findsOneWidget);

    router.go('/more');
    await tester.pumpAndSettle();
    final activities = find.byKey(const ValueKey('more-item-info-activities'));
    await tester.ensureVisible(activities);
    await tester.tap(activities);
    await tester.pumpAndSettle();
    expect(find.text('Activity list destination'), findsOneWidget);
  });

  testWidgets('renders profile, ecommerce entries, and the badge', (
    tester,
  ) async {
    await _pumpMore(tester);

    expect(find.text('ဧည့်သည် အကောင့်'), findsOneWidget);
    expect(find.text('Dhamma School Member'), findsNothing);
    expect(find.byKey(const ValueKey('guest-sign-in-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('guest-register-button')), findsOneWidget);
    expect(find.text('LEARN'), findsOneWidget);
    expect(find.text('SHOP'), findsOneWidget);
    expect(find.text('ACCOUNT'), findsOneWidget);
    expect(find.text('INFO'), findsOneWidget);
    expect(find.text('ABOUT DSF'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);

    for (final group
        in MoreMenuContent.preview
            .forSession(isLoggedIn: false, cartItemCount: 0)
            .groups) {
      for (final item in group.items) {
        expect(
          find.byKey(ValueKey('more-item-${group.id}-${item.id}')),
          findsOneWidget,
        );
      }
    }

    expect(find.byTooltip('Back to Home'), findsOneWidget);
  });

  testWidgets('Shop entry opens API-backed Shop', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_GuestRepository()),
          shopItemsProvider.overrideWith((ref) async => const []),
        ],
        child: const DsfApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('landing-continue')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('home-more-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('more-item-shop-shop')));
    await tester.pumpAndSettle();

    expect(find.text('Shop is empty'), findsOneWidget);
  });

  testWidgets('guest Cart entry uses the existing sign-in flow', (
    tester,
  ) async {
    await _pumpMore(tester);
    await tester.tap(find.byKey(const ValueKey('more-item-shop-cart')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('sign-in-email-field')), findsOneWidget);
  });

  testWidgets('guest Add to Cart opens sign-in without mutating cart', (
    tester,
  ) async {
    final repository = FakeEcommerceRepository();
    await _pumpGuestShop(tester, repository);

    await tester.tap(find.text('Add to Cart'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('sign-in-email-field')), findsOneWidget);
    expect(repository.addedItemId, isNull);
  });

  testWidgets('guest Item Detail Add to Cart opens sign-in', (tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = FakeEcommerceRepository();
    await _pumpGuestShop(tester, repository);
    await tester.tap(find.text(testShopItem.name).first);
    await tester.pumpAndSettle();
    expect(find.byType(ItemDetailPage), findsOneWidget);

    await tester.tap(find.text('Add to Cart').last);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('sign-in-email-field')), findsOneWidget);
    expect(repository.addedItemId, isNull);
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

  testWidgets('session lookup errors show retry without guest actions', (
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
    expect(find.byKey(const ValueKey('guest-sign-in-button')), findsNothing);
    expect(find.byKey(const ValueKey('guest-register-button')), findsNothing);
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
      overrides: [
        authRepositoryProvider.overrideWithValue(_GuestRepository()),
        shopItemsProvider.overrideWith((ref) async => const []),
      ],
      child: const DsfApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('landing-continue')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('home-more-button')));
  await tester.pumpAndSettle();
}

Future<void> _pumpGuestShop(
  WidgetTester tester,
  FakeEcommerceRepository repository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(_GuestRepository()),
        ecommerceRepositoryProvider.overrideWithValue(repository),
        shopItemsProvider.overrideWith((ref) async => repository.items),
        shopItemProvider.overrideWith(
          (ref, itemId) async => repository.items.first,
        ),
      ],
      child: const DsfApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('landing-continue')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('ဈေးဝယ်'));
  await tester.pumpAndSettle();
  expect(find.byType(ShopPage), findsOneWidget);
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

class _MemberRepository extends _GuestRepository {
  @override
  Future<AuthUser?> getCurrentUser() async =>
      const AuthUser(id: 1, name: 'Aung Aung', email: 'member@example.com');
}
