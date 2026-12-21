import '../../support/landing_test_helpers.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:dhamma_school_foundation/core/localization/language_selector.dart';
import 'package:dhamma_school_foundation/app/dsf_app.dart';
import 'package:dhamma_school_foundation/features/auth/auth_dependencies.dart';
import 'package:dhamma_school_foundation/features/auth/presentation/pages/sign_in_page.dart';
import 'package:dhamma_school_foundation/features/home/presentation/pages/home_page.dart';
import 'package:dhamma_school_foundation/features/home/presentation/widgets/home_header.dart';
import 'package:dhamma_school_foundation/features/home/presentation/widgets/home_bottom_navigation.dart';
import 'package:dhamma_school_foundation/features/ecommerce/domain/entities/commerce_models.dart';
import 'package:dhamma_school_foundation/core/network/api_client.dart';
import 'package:dhamma_school_foundation/features/auth/domain/entities/auth_user.dart';
import 'package:dhamma_school_foundation/features/auth/domain/failures/auth_failure.dart';
import 'package:dhamma_school_foundation/features/auth/domain/repositories/auth_repository.dart';
import 'package:dhamma_school_foundation/features/ecommerce/ecommerce_dependencies.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/pages/shop_page.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/providers/ecommerce_providers.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/pages/item_detail_page.dart';
import 'package:dhamma_school_foundation/features/more/presentation/models/more_menu_content.dart';
import 'package:dhamma_school_foundation/features/more/presentation/pages/more_page.dart';
import 'package:dhamma_school_foundation/features/more/presentation/widgets/more_menu_group.dart';
import 'package:dhamma_school_foundation/features/public_content/public_content_dependencies.dart';
import 'package:dhamma_school_foundation/features/public_content/domain/entities/public_content_models.dart';
import 'package:dhamma_school_foundation/features/public_content/presentation/pages/announcement_detail_page.dart';
import 'package:dhamma_school_foundation/features/public_content/presentation/pages/announcement_list_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/responsive_test_helpers.dart';
import '../ecommerce/ecommerce_test_support.dart';
import '../public_content/training_test_support.dart';

void main() {
  for (final systemBack in [false, true]) {
    testWidgets(
      'announcement flow returns to More with ${systemBack ? 'system' : 'toolbar'} Back',
      (tester) async {
        await _pumpMore(tester, publicContent: _AnnouncementRepository());
        final announcements = find.byKey(
          const ValueKey('more-item-info-announcements'),
        );
        await tester.ensureVisible(announcements);
        await tester.tap(announcements);
        await tester.pumpAndSettle();
        expect(find.byType(AnnouncementListPage), findsOneWidget);
        expect(find.byType(HomeBottomNavigation), findsNothing);

        await tester.tap(find.byKey(const ValueKey('announcement-card-1')));
        await tester.pumpAndSettle();
        expect(find.byType(AnnouncementDetailPage), findsOneWidget);
        expect(find.byType(HomeBottomNavigation), findsNothing);

        Future<void> back() async {
          if (systemBack) {
            await tester.binding.handlePopRoute();
          } else {
            await tester.tap(find.byTooltip(tr('Back')));
          }
          await tester.pumpAndSettle();
        }

        await back();
        expect(find.byType(AnnouncementListPage), findsOneWidget);
        await back();
        expect(find.byType(MorePage), findsOneWidget);
        await back();
        expect(find.byType(HomePage).hitTestable(), findsOneWidget);
      },
    );
  }

  testWidgets('signed-in users can sign out and open school registration', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_MemberRepository()),
          cartStateProvider.overrideWith(
            () => TestCartStateController(const Cart.empty()),
          ),
        ],
        child: const MaterialApp(home: MorePage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('more-profile-card')), findsOneWidget);
    expect(find.text('Aung Aung'), findsOneWidget);
    expect(find.byKey(const ValueKey('more-sign-out-button')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('more-item-training-school-registration')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('more-item-account-profile')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('more-item-info-announcements')),
      findsOneWidget,
    );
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
      final item = find.text(tr(destination.$2));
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
      expect(find.text(tr(destination.$2)), findsOneWidget);
    }
  });

  testWidgets('More Info opens activities and announcements', (tester) async {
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

    final activities = find.byKey(const ValueKey('more-item-info-activities'));
    final announcements = find.byKey(
      const ValueKey('more-item-info-announcements'),
    );
    expect(
      tester.getTopLeft(announcements).dy,
      greaterThan(tester.getTopLeft(activities).dy),
    );
    await tester.ensureVisible(activities);
    await tester.tap(activities);
    await tester.pumpAndSettle();
    expect(find.text('Activity list destination'), findsOneWidget);
    router.go('/more');
    await tester.pumpAndSettle();
    await tester.ensureVisible(announcements);
    await tester.tap(announcements);
    await tester.pumpAndSettle();
    expect(find.text('Announcement list destination'), findsOneWidget);
  });

  testWidgets('renders guest menus without account or school registration', (
    tester,
  ) async {
    await _pumpMore(tester);

    expect(find.byKey(const ValueKey('more-profile-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('guest-sign-in-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('guest-register-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('more-sign-out-button')), findsNothing);
    expect(
      find.byKey(const ValueKey('more-item-training-school-registration')),
      findsNothing,
    );
    expect(find.text(tr('LEARN')), findsOneWidget);
    expect(find.text(tr('SHOP')), findsNothing);
    for (final key in [
      'more-item-shop-shop',
      'more-item-shop-cart',
      'more-item-shop-orders',
    ]) {
      expect(find.byKey(ValueKey(key)), findsNothing);
    }
    expect(find.text(tr('ACCOUNT')), findsNothing);
    expect(find.text(tr('INFO')), findsOneWidget);

    for (final group
        in MoreMenuContent.preview.forSession(isLoggedIn: false).groups) {
      for (final item in group.items) {
        expect(
          find.byKey(ValueKey('more-item-${group.id}-${item.id}')),
          findsOneWidget,
        );
      }
    }

    expect(find.byTooltip(tr('Back')), findsOneWidget);
  });

  testWidgets('Shop tab opens the catalog and exposes Cart and Orders', (
    tester,
  ) async {
    await _pumpGuestShop(tester, FakeEcommerceRepository());
    expect(find.byTooltip(tr('Open Cart')), findsOneWidget);
    expect(find.byTooltip(tr('Orders')), findsOneWidget);
  });

  testWidgets('guest Cart icon uses the existing sign-in flow', (tester) async {
    await _pumpGuestShop(tester, FakeEcommerceRepository());
    await tester.tap(find.byTooltip(tr('Open Cart')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sign-in-email-field')), findsOneWidget);
  });

  for (final systemBack in [false, true]) {
    testWidgets(
      'canceling guest Cart preserves navigation with ${systemBack ? 'system' : 'toolbar'} Back',
      (tester) async {
        await _pumpGuestShop(tester, FakeEcommerceRepository());
        await tester.tap(find.byTooltip(tr('Open Cart')));
        await tester.pumpAndSettle();
        expect(find.byType(SignInPage), findsOneWidget);

        if (systemBack) {
          await tester.binding.handlePopRoute();
        } else {
          await tester.tap(find.byTooltip(tr('Back')));
        }
        await tester.pumpAndSettle();
        expect(find.byType(ShopPage), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('home-more-button')));
        await tester.pumpAndSettle();
        expect(find.byType(MorePage), findsOneWidget);

        if (systemBack) {
          await tester.binding.handlePopRoute();
        } else {
          await tester.tap(find.byKey(const ValueKey('more-back-button')));
        }
        await tester.pumpAndSettle();
        expect(find.byType(ShopPage), findsOneWidget);

        await tester.tap(find.text(tr('ပင်မ')).hitTestable());
        await tester.pumpAndSettle();
        expect(find.byType(HomePage).hitTestable(), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('home-more-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('more-back-button')));
        await tester.pumpAndSettle();
        expect(find.byType(HomePage).hitTestable(), findsOneWidget);
        expect(find.byType(SignInPage), findsNothing);
      },
    );
  }

  testWidgets('language control appears only on Home without a profile icon', (
    tester,
  ) async {
    await _pumpMore(tester);
    expect(find.byType(LanguageAction).hitTestable(), findsNothing);

    await tester.tap(find.byKey(const ValueKey('more-back-button')));
    await tester.pumpAndSettle();
    final header = find.byType(HomeHeader);
    expect(
      find.descendant(of: header, matching: find.byType(LanguageAction)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: header, matching: find.byIcon(Icons.person_outline)),
      findsNothing,
    );

    await tester.tap(find.text(tr('ဈေးဝယ်')).hitTestable());
    await tester.pumpAndSettle();
    expect(find.byType(LanguageAction).hitTestable(), findsNothing);
    await tester.tap(find.byKey(const ValueKey('home-more-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('guest-sign-in-button')));
    await tester.pumpAndSettle();
    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.byType(LanguageAction).hitTestable(), findsNothing);
  });

  testWidgets('guest Add to Cart opens sign-in without mutating cart', (
    tester,
  ) async {
    final repository = FakeEcommerceRepository();
    await _pumpGuestShop(tester, repository);

    await tester.tap(find.text(tr('Add to Cart')));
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

    await tester.tap(find.text(tr('Add to Cart')).last);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('sign-in-email-field')), findsOneWidget);
    expect(repository.addedItemId, isNull);
    await tester.tap(find.byTooltip(tr('Back')));
    await tester.pumpAndSettle();
    expect(find.byType(ItemDetailPage), findsOneWidget);
  });

  testWidgets('More hides unlinked entries and back returns to Home', (
    tester,
  ) async {
    await _pumpMore(tester);

    expect(find.text(tr('ABOUT DSF')), findsNothing);
    expect(
      find.byKey(const ValueKey('more-item-learn-publications')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('more-back-button')));
    await tester.pumpAndSettle();

    expect(
      find.text(tr('ဓမ္မစကူးလ်\nဖောင်ဒေးရှင်း(ဗဟို)')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('home-bottom-navigation')),
      findsOneWidget,
    );
  });

  testWidgets('More shows retry when session lookup fails', (tester) async {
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
    expect(find.text(tr('LEARN')), findsOneWidget);
  });

  testWidgets('configuration errors do not expose protected menu entries', (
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

    expect(
      find.byKey(const ValueKey('more-item-training-school-registration')),
      findsNothing,
    );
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

    expect(find.text(tr('LEARN')), findsOneWidget);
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
      expect(find.text(tr('LEARN')), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const ValueKey('more-content-scroll'))).width,
        viewport.width,
      );

      final backButton = find.byKey(const ValueKey('more-back-button'));
      expect(tester.getSize(backButton).height, greaterThanOrEqualTo(48));
      expect(tester.getTopLeft(backButton).dy, greaterThanOrEqualTo(24));

      final menuItem = find.byKey(const ValueKey('more-item-training-tot'));
      expect(tester.getSize(menuItem).height, greaterThanOrEqualTo(48));
    }
  });
}

Future<void> _pumpMore(
  WidgetTester tester, {
  FakeTrainingRepository? publicContent,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(_GuestRepository()),
        ecommerceRepositoryProvider.overrideWithValue(
          FakeEcommerceRepository(),
        ),
        publicContentRepositoryProvider.overrideWithValue(
          publicContent ?? FakeTrainingRepository(),
        ),
        shopItemsProvider.overrideWith((ref) async => const []),
      ],
      child: const DsfApp(),
    ),
  );
  await tester.pumpAndSettle();
  await enterHomeFromLanding(tester);
  await tester.tap(find.byKey(const ValueKey('home-more-button')));
  await tester.pumpAndSettle();
}

class _AnnouncementRepository extends FakeTrainingRepository {
  static const announcement = Announcement(
    id: 1,
    title: 'School announcement',
    content: 'Announcement details',
    status: true,
  );

  @override
  Future<PublicContentPage<Announcement>> getAnnouncements({
    required int page,
    int perPage = 15,
  }) async => const PublicContentPage(
    items: [announcement],
    currentPage: 1,
    lastPage: 1,
    perPage: 15,
    total: 1,
  );

  @override
  Future<Announcement> getAnnouncement(int id) async => announcement;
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
        publicContentRepositoryProvider.overrideWithValue(
          FakeTrainingRepository(),
        ),
        shopItemsProvider.overrideWith((ref) async => repository.items),
        shopItemProvider.overrideWith(
          (ref, itemId) async => repository.items.first,
        ),
      ],
      child: const DsfApp(),
    ),
  );
  await tester.pumpAndSettle();
  await enterHomeFromLanding(tester);
  await tester.tap(find.text(tr('ဈေးဝယ်')));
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
    required String code,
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
