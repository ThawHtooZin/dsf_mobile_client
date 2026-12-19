import 'package:dhamma_school_foundation/core/localization/language_preferences.dart';
import 'package:dhamma_school_foundation/core/localization/locale_provider.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryLanguagePreferences extends LanguagePreferences {
  final writes = <Locale>[];
  bool failWrites = false;

  @override
  Future<void> write(Locale locale) async {
    if (failWrites) throw StateError('Storage unavailable');
    writes.add(locale);
  }
}

void main() {
  tearDown(() => TranslationRuntime.locale = const Locale('my'));

  test('only supported codes are accepted', () {
    expect(LanguagePreferences.parse('en'), const Locale('en'));
    expect(LanguagePreferences.parse('my'), const Locale('my'));
    expect(LanguagePreferences.parse(null), const Locale('my'));
    expect(LanguagePreferences.parse('fr'), const Locale('my'));
  });

  test('selection updates immediately and writes in order', () async {
    final storage = MemoryLanguagePreferences();
    final container = ProviderContainer(
      overrides: [languagePreferencesProvider.overrideWithValue(storage)],
    );
    addTearDown(container.dispose);
    expect(container.read(localeProvider), const Locale('my'));
    final controller = container.read(localeProvider.notifier);
    controller.select(const Locale('en'));
    controller.select(const Locale('my'));
    controller.select(const Locale('en'));
    expect(container.read(localeProvider), const Locale('en'));
    expect(tr('Sign In'), 'Sign In');
    await Future<void>.delayed(Duration.zero);
    expect(storage.writes, const [Locale('en'), Locale('my'), Locale('en')]);
  });

  test('storage failure leaves selection usable', () async {
    final storage = MemoryLanguagePreferences()..failWrites = true;
    final container = ProviderContainer(
      overrides: [
        languagePreferencesProvider.overrideWithValue(storage),
        initialLanguageProvider.overrideWithValue(const Locale('en')),
      ],
    );
    addTearDown(container.dispose);
    expect(container.read(localeProvider), const Locale('en'));
    container.read(localeProvider.notifier).select(const Locale('my'));
    await Future<void>.delayed(Duration.zero);
    expect(container.read(localeProvider), const Locale('my'));
    expect(tr('ပင်မ'), 'ပင်မ');
    expect(displayNumber(1234), isNotEmpty);
  });

  test('existing copy and parameterized messages translate', () {
    TranslationRuntime.locale = const Locale('en');
    expect(tr('ပင်မ'), 'Home');
    expect(trFormat('နေ့စွဲ  {p0}', ['2026-12-15']), 'Date  2026-12-15');
    expect(trFormat('Cancel {p0}?', ['#123']), 'Cancel #123?');
    TranslationRuntime.locale = const Locale('my');
    expect(tr('ပင်မ'), 'ပင်မ');
    expect(displayNumber(1234), isNotEmpty);
    expect(tr('Sign In'), 'အကောင့်ဝင်ရန်');
    expect(trFormat('Cancel {p0}?', ['#123']), contains('#123'));
  });
}
