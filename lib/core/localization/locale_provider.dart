import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'language_preferences.dart';
import 'translations.dart';

final initialLanguageProvider = Provider<Locale>(
  (ref) => LanguagePreferences.fallback,
);
final languagePreferencesProvider = Provider<LanguagePreferences>(
  (ref) => const LanguagePreferences(),
);
final localeProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

class LocaleController extends Notifier<Locale> {
  Future<void> _writes = Future<void>.value();

  @override
  Locale build() {
    final locale = ref.watch(initialLanguageProvider);
    TranslationRuntime.locale = locale;
    return locale;
  }

  void select(Locale locale) {
    final supported = LanguagePreferences.parse(locale.languageCode);
    if (state == supported) return;
    TranslationRuntime.locale = supported;
    state = supported;
    final preferences = ref.read(languagePreferencesProvider);
    // Keep writes ordered even if the user switches repeatedly.
    _writes = _writes.then((_) async {
      try {
        await preferences.write(supported);
      } catch (_) {
        // The current session remains usable if device storage is unavailable.
      }
    });
  }
}
