import 'package:cached_network_image/cached_network_image.dart';
import '../../support/landing_test_helpers.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:dhamma_school_foundation/app/dsf_app.dart';
import 'package:dhamma_school_foundation/core/theme/dsf_theme.dart';
import 'package:dhamma_school_foundation/features/auth/auth_dependencies.dart';
import 'package:dhamma_school_foundation/features/auth/domain/entities/auth_user.dart';
import 'package:dhamma_school_foundation/features/auth/domain/repositories/auth_repository.dart';
import 'package:dhamma_school_foundation/features/ecommerce/domain/entities/commerce_models.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/providers/ecommerce_providers.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/pages/shop_page.dart';
import 'package:dhamma_school_foundation/features/home/presentation/models/home_preview_content.dart';
import 'package:dhamma_school_foundation/features/home/presentation/pages/home_page.dart';
import 'package:dhamma_school_foundation/features/home/presentation/providers/home_preview_provider.dart';
import 'package:dhamma_school_foundation/features/home/presentation/widgets/home_hero_banner.dart';
import 'package:dhamma_school_foundation/features/notifications/presentation/providers/notification_provider.dart';
import 'package:dhamma_school_foundation/features/public_content/domain/entities/public_content_models.dart';
import 'package:dhamma_school_foundation/features/public_content/presentation/providers/public_content_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/responsive_test_helpers.dart';

void main() {
  testWidgets('renders the complete static Home preview', (tester) async {
    await _pumpAppAtHome(tester);

    expect(find.text(tr('ဓမ္မစကူးလ်\nဖောင်ဒေးရှင်း(ဗဟို)')), findsOneWidget);
    expect(find.bySemanticsLabel(tr('DSF Home hero image')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('home-bottom-navigation')),
      findsOneWidget,
    );

    for (final shortcut in HomePreviewContent.preview.shortcuts) {
      expect(
        find.byKey(ValueKey('home-shortcut-${shortcut.id}')),
        findsOneWidget,
      );
    }

    for (final section in HomePreviewSection.values) {
      expect(
        find.byKey(ValueKey('home-section-${section.name}')),
        findsOneWidget,
      );
    }
    expect(
      find.byKey(const ValueKey('home-section-announcements-see-all')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('home-section-activities-see-all')),
      findsOneWidget,
    );
  });

  testWidgets('More navigation opens the approved More route', (tester) async {
    await _pumpAppAtHome(tester);

    await tester.tap(find.byKey(const ValueKey('home-more-button')));
    await tester.pumpAndSettle();

    expect(find.text(tr('LEARN')), findsOneWidget);
  });

  testWidgets('bottom Shop tab opens the API-backed catalog', (tester) async {
    final items = _shopItems();
    await _pumpAppAtHome(tester, shopItems: items);

    await tester.tap(find.text(tr('ဈေးဝယ်')));
    await tester.pumpAndSettle();

    expect(find.text(tr('Shop')), findsOneWidget);
    expect(find.text(items.first.name), findsOneWidget);
  });

  testWidgets('bottom navigation marks the active tab', (tester) async {
    await _pumpAppAtHome(tester);

    bool selected(String key) => tester
        .widget<Semantics>(
          find
              .descendant(
                of: find.byKey(ValueKey(key)).hitTestable(),
                matching: find.byType(Semantics),
              )
              .first,
        )
        .properties
        .selected!;

    expect(selected('home-nav-home'), isTrue);
    expect(selected('home-nav-shop'), isFalse);
    await tester.tap(find.byKey(const ValueKey('home-nav-shop')));
    await tester.pumpAndSettle();
    expect(selected('home-nav-home'), isFalse);
    expect(selected('home-nav-shop'), isTrue);
  });

  testWidgets('main tabs slide both ways and retain Shop state', (
    tester,
  ) async {
    await _pumpAppAtHome(tester, shopItems: _shopItems());

    await tester.tap(find.text(tr('ဈေးဝယ်')).hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getTopLeft(find.byType(ShopPage)).dx, greaterThan(0));
    await tester.pumpAndSettle();

    final search = find.byKey(const ValueKey('shop-search-field'));
    await tester.enterText(search, 'product');
    tester.testTextInput.hide();
    await tester.tap(find.text(tr('ပင်မ')).hitTestable());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('home-content-scroll'))).dx,
      lessThan(0),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(tr('ဈေးဝယ်')).hitTestable());
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(search).controller!.text, 'product');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('home-content-scroll')).hitTestable(),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('swiping left from Shop opens More and returns to Shop', (
    tester,
  ) async {
    await _pumpAppAtHome(tester, shopItems: _shopItems());
    await tester.tap(find.byKey(const ValueKey('home-nav-shop')).hitTestable());
    await tester.pumpAndSettle();

    final search = find.byKey(const ValueKey('shop-search-field'));
    await tester.enterText(search, 'product');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    await tester.drag(
      find.byKey(const ValueKey('shop-product-grid')),
      const Offset(-250, 0),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final more = find.byKey(const ValueKey('more-content-scroll'));
    expect(more, findsOneWidget);
    expect(tester.getTopLeft(more).dx, greaterThan(0));
    await tester.pumpAndSettle();

    await tester.drag(more, const Offset(250, 0));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(search).controller!.text, 'product');
    expect(
      find.byKey(const ValueKey('shop-product-grid')).hitTestable(),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Shop section All opens the catalog and displays real products', (
    tester,
  ) async {
    final items = _shopItems();
    await _pumpAppAtHome(tester, shopItems: items);
    final seeAll = find.byKey(const ValueKey('home-section-shop-see-all'));
    await tester.ensureVisible(seeAll);
    await tester.tap(seeAll);
    await tester.pumpAndSettle();

    expect(find.text(tr('Shop')), findsOneWidget);
    expect(find.text(items.first.name), findsOneWidget);
  });

  testWidgets('Home Shop carousel shows API images and opens item details', (
    tester,
  ) async {
    final items = _shopItems();
    await _pumpAppAtHome(tester, shopItems: items);
    final carousel = find.byKey(const ValueKey('home-shop-carousel'));
    await tester.ensureVisible(carousel);
    await tester.pumpAndSettle();

    final thirdCard = find.byKey(ValueKey('home-card-${items[2].id}'));
    final thirdCardInitialLeft = tester.getTopLeft(thirdCard).dx;
    expect(
      tester
          .widget<Image>(
            find.descendant(
              of: find.byKey(ValueKey('home-image-${items.first.id}')),
              matching: find.byType(Image),
            ),
          )
          .image,
      isA<CachedNetworkImageProvider>().having(
        (image) => image.url,
        'url',
        items.first.imageUrl,
      ),
    );
    expect(find.byIcon(Icons.add), findsNothing);

    await tester.drag(carousel, const Offset(-240, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(thirdCard).dx, lessThan(thirdCardInitialLeft));

    final firstCard = find.byKey(ValueKey('home-card-${items.first.id}'));
    await tester.ensureVisible(firstCard);
    await tester.tap(firstCard);
    await tester.pumpAndSettle();
    expect(find.text(items.first.name), findsOneWidget);
    expect(find.text(tr('Currently unavailable')), findsNothing);
  });

  for (final width in [320.0, 390.0]) {
    for (final count in [2, 4]) {
      testWidgets(
        'Shop previews a partial next card with $count products at $width',
        (tester) async {
          setResponsiveTestViewport(tester, Size(width, 844));
          addTearDown(() => resetResponsiveTestViewport(tester));
          final items = _shopItems().take(count).toList();
          await _pumpAppAtHome(tester, shopItems: items);

          final carousel = find.byKey(const ValueKey('home-shop-carousel'));
          await tester.ensureVisible(carousel);
          await tester.pumpAndSettle();

          final nextCard = find.byKey(
            ValueKey('home-card-${items[count == 2 ? 1 : 2].id}'),
          );
          final edge = tester.getRect(carousel).right;
          expect(tester.getRect(nextCard).left, lessThan(edge));
          expect(tester.getRect(nextCard).right, greaterThan(edge));
          expect(find.byIcon(Icons.swipe_rounded), findsNothing);

          await tester.drag(carousel, const Offset(-220, 0));
          await tester.pumpAndSettle();
          expect(tester.getRect(nextCard).right, lessThanOrEqualTo(edge + 1));
          expect(carousel.hitTestable(), findsOneWidget);
        },
      );
    }
  }

  testWidgets('A single shop product does not show a swipe hint', (
    tester,
  ) async {
    await _pumpAppAtHome(tester, shopItems: _shopItems().take(1).toList());
    expect(find.byIcon(Icons.swipe_rounded), findsNothing);
    expect(find.byKey(const ValueKey('home-shop-carousel')), findsNothing);
  });

  testWidgets('shows an empty message while retaining each section heading', (
    tester,
  ) async {
    const emptyContent = HomePreviewContent(items: [], shortcuts: []);
    await _pumpAppAtHome(tester, content: emptyContent);

    expect(find.text(tr('No announcements are available.')), findsOneWidget);
    expect(find.text(tr('No activities are available.')), findsOneWidget);
    expect(find.text(tr('Available items will appear here.')), findsOneWidget);
    for (final section in HomePreviewSection.values) {
      expect(
        find.byKey(ValueKey('home-section-${section.name}')),
        findsOneWidget,
      );
    }
  });

  testWidgets('uses stable image fallbacks and supports narrow large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationInboxProvider.overrideWith(_StubNotificationInbox.new),
          shopItemsProvider.overrideWith((ref) async => const <ShopItem>[]),
          announcementPreviewProvider.overrideWith(
            (ref) async => const <Announcement>[],
          ),
          activityPreviewProvider.overrideWith(
            (ref) async => const <Activity>[],
          ),
        ],
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 800),
              textScaler: TextScaler.linear(1.5),
            ),
            child: const HomePage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();

    expect(find.byIcon(Icons.image_outlined), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home fits phone widths and preserves safe-area/touch targets', (
    tester,
  ) async {
    addTearDown(() => resetResponsiveTestViewport(tester));

    for (final viewport in responsivePhoneViewports()) {
      setResponsiveTestViewport(tester, viewport);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            notificationInboxProvider.overrideWith(_StubNotificationInbox.new),
            shopItemsProvider.overrideWith((ref) async => const <ShopItem>[]),
            announcementPreviewProvider.overrideWith(
              (ref) async => const <Announcement>[],
            ),
            activityPreviewProvider.overrideWith(
              (ref) async => const <Activity>[],
            ),
          ],
          child: MaterialApp(
            home: MediaQuery(
              data: responsiveMediaQueryData(viewport),
              child: const HomePage(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull, reason: 'Viewport: $viewport');
      expect(
        tester.getSize(find.byKey(const ValueKey('home-content-scroll'))).width,
        viewport.width,
        reason: 'Home content is constrained at $viewport',
      );
      final contentRect = tester.getRect(
        find.byKey(const ValueKey('home-content-scroll')),
      );
      expect(contentRect.left, greaterThanOrEqualTo(0));
      expect(contentRect.right, lessThanOrEqualTo(viewport.width));

      final heroSize = tester.getSize(find.byType(HomeHeroBanner));
      expect(
        heroSize.width / heroSize.height,
        closeTo(2.1, 0.02),
        reason: 'Home hero aspect ratio changed at $viewport',
      );
      final heroBottom = tester.getBottomLeft(find.byType(HomeHeroBanner)).dy;
      final shortcutsTop = tester
          .getTopLeft(find.byKey(const ValueKey('home-shortcut-shop')))
          .dy;
      expect(
        shortcutsTop - heroBottom,
        lessThanOrEqualTo(16),
        reason: 'Hero-to-shortcut spacing is too large at $viewport',
      );

      final moreButton = find.byKey(const ValueKey('home-more-button'));
      expect(tester.getSize(moreButton).height, greaterThanOrEqualTo(48));
      final bottomNavigation = find.byKey(
        const ValueKey('home-bottom-navigation'),
      );
      expect(
        tester.getBottomRight(bottomNavigation).dy,
        closeTo(viewport.height, 0.1),
      );
      expect(
        (tester.widget<DecoratedBox>(bottomNavigation).decoration
                as BoxDecoration)
            .color,
        DsfColors.primary,
      );
    }
  });
}

Future<void> _pumpAppAtHome(
  WidgetTester tester, {
  HomePreviewContent? content,
  List<ShopItem>? shopItems,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        notificationInboxProvider.overrideWith(_StubNotificationInbox.new),
        authRepositoryProvider.overrideWithValue(_GuestAuthRepository()),
        shopItemsProvider.overrideWith(
          (ref) async => shopItems ?? const <ShopItem>[],
        ),
        announcementPreviewProvider.overrideWith(
          (ref) async => const <Announcement>[],
        ),
        activityPreviewProvider.overrideWith((ref) async => const <Activity>[]),
        if (shopItems != null)
          shopItemProvider.overrideWith(
            (ref, itemId) async =>
                shopItems.firstWhere((item) => item.id == itemId),
          ),
        if (content != null)
          homePreviewContentProvider.overrideWithValue(content),
      ],
      child: const DsfApp(),
    ),
  );
  await tester.pumpAndSettle();
  await enterHomeFromLanding(tester);
}

List<ShopItem> _shopItems() => [
  for (var id = 1; id <= 4; id++)
    ShopItem(
      id: id,
      name: 'API product $id',
      category: 'Books',
      description: 'Real catalog item $id',
      price: 2000 * id,
      imageUrl: 'https://example.test/items/$id.jpg',
      maxStock: 10,
    ),
];

class _GuestAuthRepository implements AuthRepository {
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

class _StubNotificationInbox extends NotificationInboxController {
  @override
  NotificationInboxState build() => const NotificationInboxState();
}
