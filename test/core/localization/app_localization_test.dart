import '../../support/landing_test_helpers.dart';
import 'package:dhamma_school_foundation/app/dsf_app.dart';
import 'package:dhamma_school_foundation/core/localization/language_preferences.dart';
import 'package:dhamma_school_foundation/core/localization/language_selector.dart';
import 'package:dhamma_school_foundation/core/localization/locale_provider.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:dhamma_school_foundation/features/auth/auth_dependencies.dart';
import 'package:dhamma_school_foundation/features/ecommerce/ecommerce_dependencies.dart';
import 'package:dhamma_school_foundation/features/public_content/public_content_dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../features/ecommerce/ecommerce_test_support.dart';
import '../../features/public_content/training_test_support.dart';

class _SavedLanguage extends LanguagePreferences {
  Locale saved = const Locale('my');

  @override
  Future<Locale> read() async => saved;

  @override
  Future<void> write(Locale locale) async => saved = locale;
}

Future<Widget> _launch(_SavedLanguage preferences) async => ProviderScope(
  overrides: [
    authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
    ecommerceRepositoryProvider.overrideWithValue(FakeEcommerceRepository()),
    publicContentRepositoryProvider.overrideWithValue(FakeTrainingRepository()),
    initialLanguageProvider.overrideWithValue(await preferences.read()),
    languagePreferencesProvider.overrideWithValue(preferences),
  ],
  child: const DsfApp(),
);

void main() {
  tearDown(() => TranslationRuntime.locale = const Locale('my'));

  testWidgets('Home Shop shortcut keeps Burmese and uses Shop in English', (
    tester,
  ) async {
    await tester.pumpWidget(await _launch(_SavedLanguage()));
    await tester.pumpAndSettle();
    await enterHomeFromLanding(tester);
    final shortcut = find.byKey(const ValueKey('home-shortcut-shop'));
    expect(
      find.descendant(of: shortcut, matching: find.text('ဈေးဝယ်ရန်')),
      findsOneWidget,
    );

    await tester.tap(find.byType(LanguageAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: shortcut, matching: find.text('Shop')),
      findsOneWidget,
    );
  });

  testWidgets('real app restores the selected language on relaunch', (
    tester,
  ) async {
    final preferences = _SavedLanguage();
    await tester.pumpWidget(await _launch(preferences));
    await tester.pumpAndSettle();
    await enterHomeFromLanding(tester);
    expect(
      Localizations.localeOf(tester.element(find.byType(LanguageAction))),
      const Locale('my'),
    );
    await tester.tap(find.byType(LanguageAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(preferences.saved, const Locale('en'));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(await _launch(preferences));
    await tester.pumpAndSettle();
    expect(
      Localizations.localeOf(
        tester.element(find.byKey(const ValueKey('landing-continue'))),
      ),
      const Locale('en'),
    );
  });
}
