import 'package:dhamma_school_foundation/core/localization/language_preferences.dart';
import 'package:dhamma_school_foundation/core/localization/language_selector.dart';
import 'package:dhamma_school_foundation/core/localization/locale_provider.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:dhamma_school_foundation/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class NoopPreferences extends LanguagePreferences {
  @override
  Future<void> write(Locale locale) async {}
}

void main() {
  tearDown(() => TranslationRuntime.locale = const Locale('my'));

  testWidgets('selector changes language without clearing form input', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          languagePreferencesProvider.overrideWithValue(NoopPreferences()),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            return MaterialApp(
              locale: ref.watch(localeProvider),
              supportedLocales: LanguagePreferences.supported,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: Scaffold(
                appBar: AppBar(actions: const [LanguageAction()]),
                body: const Column(children: [_Label(), TextField()]),
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ပင်မ'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'School name');
    await tester.tap(find.byType(LanguageAction));
    await tester.pumpAndSettle();
    final dialog = find.byType(Dialog);
    expect(dialog, findsOneWidget);
    expect(
      find.descendant(of: dialog, matching: find.byIcon(Icons.translate)),
      findsOneWidget,
    );
    expect(
      (tester.getCenter(dialog) - tester.getCenter(find.byType(Scaffold)))
          .distance,
      lessThan(1),
    );
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('School name'), findsOneWidget);
    await tester.tap(find.byType(LanguageAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text('မြန်မာ'));
    await tester.pumpAndSettle();
    expect(find.text('ပင်မ'), findsOneWidget);
    expect(find.text('School name'), findsOneWidget);
  });
}

class _Label extends StatelessWidget {
  const _Label();
  @override
  Widget build(BuildContext context) => Text(localized(context, 'ပင်မ'));
}
