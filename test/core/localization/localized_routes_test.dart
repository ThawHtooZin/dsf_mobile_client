import 'package:dhamma_school_foundation/core/localization/language_preferences.dart';
import 'package:dhamma_school_foundation/core/localization/language_selector.dart';
import 'package:dhamma_school_foundation/core/localization/locale_provider.dart';
import 'package:dhamma_school_foundation/features/home/presentation/widgets/home_bottom_navigation.dart';
import 'package:dhamma_school_foundation/features/school_registration/presentation/widgets/registration_field.dart';
import 'package:dhamma_school_foundation/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryPreferences extends LanguagePreferences {
  @override
  Future<void> write(Locale locale) async {}
}

void main() {
  testWidgets(
    'navigation and registration fit both languages with large text',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            languagePreferencesProvider.overrideWithValue(_MemoryPreferences()),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              return MaterialApp(
                locale: ref.watch(localeProvider),
                supportedLocales: LanguagePreferences.supported,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(1.8)),
                  child: child!,
                ),
                home: Scaffold(
                  appBar: AppBar(actions: const [LanguageAction()]),
                  body: SingleChildScrollView(
                    child: RegistrationField(
                      field: 'schoolName',
                      label: 'ကျောင်းအမည်',
                      value: '',
                      onChanged: (_) {},
                    ),
                  ),
                  bottomNavigationBar: const HomeBottomNavigation(),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('ကျောင်းအမည်'), findsOneWidget);
      await tester.tap(find.byType(LanguageAction));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(find.text('School name'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
