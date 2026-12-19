import 'package:dhamma_school_foundation/app/dsf_app.dart';
import 'package:dhamma_school_foundation/core/localization/language_preferences.dart';
import 'package:dhamma_school_foundation/core/localization/language_selector.dart';
import 'package:dhamma_school_foundation/core/localization/locale_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

class _DevicePreferences extends LanguagePreferences {
  Locale saved = const Locale('my');

  @override
  Future<Locale> read() async => saved;

  @override
  Future<void> write(Locale locale) async => saved = locale;
}

Future<Widget> _launch(_DevicePreferences preferences) async {
  final initial = await preferences.read();
  return ProviderScope(
    overrides: [
      initialLanguageProvider.overrideWithValue(initial),
      languagePreferencesProvider.overrideWithValue(preferences),
    ],
    child: const DsfApp(),
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('selection survives a fresh app launch', (tester) async {
    final preferences = _DevicePreferences();
    await tester.pumpWidget(await _launch(preferences));
    await tester.pump(const Duration(seconds: 4));
    await tester.tap(find.byKey(const ValueKey('landing-continue')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(LanguageAction));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('English'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(
      Localizations.localeOf(tester.element(find.byType(LanguageAction))),
      const Locale('en'),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(await _launch(preferences));
    await tester.pump(const Duration(seconds: 4));
    await tester.tap(find.byKey(const ValueKey('landing-continue')));
    await tester.pumpAndSettle();
    expect(
      Localizations.localeOf(tester.element(find.byType(LanguageAction))),
      const Locale('en'),
    );
  });
}
