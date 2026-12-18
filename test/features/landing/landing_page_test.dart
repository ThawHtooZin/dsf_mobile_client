import '../../support/landing_test_helpers.dart';
import 'package:dsf_mobile_client/core/localization/translations.dart';
import 'package:dsf_mobile_client/app/dsf_app.dart';
import 'package:dsf_mobile_client/features/landing/presentation/pages/landing_page.dart';
import 'package:dsf_mobile_client/features/auth/auth_dependencies.dart';
import 'package:dsf_mobile_client/features/ecommerce/ecommerce_dependencies.dart';
import 'package:dsf_mobile_client/features/public_content/public_content_dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/responsive_test_helpers.dart';
import '../ecommerce/ecommerce_test_support.dart';
import '../public_content/training_test_support.dart';

void main() {
  testWidgets('Landing content animates downward one element at a time', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: DsfApp()));

    final logoFade = _fadeFor(tester, 'logo');
    final organizationFade = _fadeFor(tester, 'organization');
    final welcomeFade = _fadeFor(tester, 'welcome');
    final buttonFade = _fadeFor(tester, 'button');
    final logoSlide = _slideFor(tester, 'logo');
    final organizationSlide = _slideFor(tester, 'organization');
    final welcomeSlide = _slideFor(tester, 'welcome');
    final buttonSlide = _slideFor(tester, 'button');
    final logo = find.byKey(const ValueKey('landing-logo'));
    final organization = find.text(tr('ဓမ္မစကူးလ် ဖောင်ဒေးရှင်း(ဗဟိုရုံး)'));
    final welcome = find.text(
      tr('ပညာပြည့်ဝ နှလုံးလှဖို့ ဓမ္မအမွေ ဖြန့်ဝေစို့'),
    );
    final button = find.byKey(const ValueKey('landing-continue'));
    final initialLogoTop = tester.getTopLeft(logo).dy;
    final initialOrganizationTop = tester.getTopLeft(organization).dy;
    final initialWelcomeTop = tester.getTopLeft(welcome).dy;
    final initialButtonTop = tester.getTopLeft(button).dy;

    expect(logoFade.opacity.value, 0);
    expect(organizationFade.opacity.value, 0);
    expect(welcomeFade.opacity.value, 0);
    expect(buttonFade.opacity.value, 0);
    expect(logoSlide.position.value.dy, lessThan(0));
    expect(organizationSlide.position.value.dy, lessThan(0));
    expect(welcomeSlide.position.value.dy, lessThan(0));
    expect(buttonSlide.position.value.dy, lessThan(0));
    expect(organization, findsOneWidget);
    expect(welcome, findsOneWidget);

    await tester.pump(const Duration(milliseconds: 750));
    expect(logoFade.opacity.value, 1);
    expect(organizationFade.opacity.value, 0);
    expect(welcomeFade.opacity.value, 0);
    expect(buttonFade.opacity.value, 0);

    await tester.pump(const Duration(milliseconds: 750));
    expect(organizationFade.opacity.value, 1);
    expect(welcomeFade.opacity.value, 0);
    expect(buttonFade.opacity.value, 0);

    await tester.pump(const Duration(milliseconds: 750));
    expect(welcomeFade.opacity.value, 1);
    expect(buttonFade.opacity.value, 0);

    await tester.pump(const Duration(milliseconds: 750));
    await tester.pumpAndSettle();

    expect(logoSlide.position.value.dy, 0);
    expect(organizationSlide.position.value.dy, 0);
    expect(welcomeSlide.position.value.dy, 0);
    expect(buttonSlide.position.value.dy, 0);
    expect(tester.getTopLeft(logo).dy, greaterThan(initialLogoTop));
    expect(
      tester.getTopLeft(organization).dy,
      greaterThan(initialOrganizationTop),
    );
    expect(tester.getTopLeft(welcome).dy, greaterThan(initialWelcomeTop));
    expect(tester.getTopLeft(button).dy, greaterThan(initialButtonTop));
  });

  testWidgets('Landing Page displays approved content and opens Home', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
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

    expect(find.text(tr('ဓမ္မစကူးလ် ဖောင်ဒေးရှင်း(ဗဟိုရုံး)')), findsOneWidget);
    expect(find.text(tr('Dhamma School')), findsOneWidget);
    expect(find.byKey(const ValueKey('landing-watermark')), findsOneWidget);
    expect(
      find.text(tr('ပညာပြည့်ဝ နှလုံးလှဖို့ ဓမ္မအမွေ ဖြန့်ဝေစို့')),
      findsOneWidget,
    );

    final continueButton = find.byKey(const ValueKey('landing-continue'));
    expect(continueButton, findsOneWidget);
    expect(tester.getSize(continueButton).height, greaterThanOrEqualTo(48));

    await enterHomeFromLanding(tester);

    expect(find.bySemanticsLabel(tr('DSF Home hero image')), findsOneWidget);
  });

  testWidgets('Landing fits phone widths with accessible text scaling', (
    tester,
  ) async {
    addTearDown(() => resetResponsiveTestViewport(tester));

    for (final viewport in responsivePhoneViewports()) {
      setResponsiveTestViewport(tester, viewport);
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            key: ValueKey('landing-$viewport'),
            data: responsiveMediaQueryData(viewport),
            child: const LandingPage(),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 3));

      expect(tester.takeException(), isNull, reason: 'Viewport: $viewport');
      final logo = find.byKey(const ValueKey('landing-logo'));
      await tester.ensureVisible(logo);
      await tester.pump();
      expect(
        tester.getTopLeft(logo).dy,
        greaterThanOrEqualTo(24),
        reason: 'Landing logo is clipped at $viewport',
      );

      final logoSize = tester.getSize(logo);
      expect(logoSize.width, lessThanOrEqualTo(viewport.width));
      if (viewport.width == 412) {
        expect(logoSize.width, greaterThan(156));
      }

      final button = find.byKey(const ValueKey('landing-continue'));
      await tester.ensureVisible(button);
      await tester.pump();
      final buttonRect = tester.getRect(button);
      expect(buttonRect.height, greaterThanOrEqualTo(48));
      expect(buttonRect.left, greaterThanOrEqualTo(24));
      expect(buttonRect.right, lessThanOrEqualTo(viewport.width - 24));
      expect(buttonRect.bottom, lessThanOrEqualTo(viewport.height - 24));
    }
  });
}

FadeTransition _fadeFor(WidgetTester tester, String element) {
  return tester.widget<FadeTransition>(
    find.byKey(ValueKey('landing-$element-fade')),
  );
}

SlideTransition _slideFor(WidgetTester tester, String element) {
  return tester.widget<SlideTransition>(
    find.byKey(ValueKey('landing-$element-slide')),
  );
}
