import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import 'translation_lookup.g.dart';

/// Bridge for existing UI copy. New widgets can use AppLocalizations.of(context).
class TranslationRuntime {
  static Locale? _locale;

  static bool get initialized => _locale != null;
  static Locale get locale => _locale ?? const Locale('my');
  static set locale(Locale value) => _locale = value;
  static final _localizations = <String, AppLocalizations>{};

  static AppLocalizations get messages => _localizations.putIfAbsent(
    locale.languageCode,
    () => lookupAppLocalizations(locale),
  );
}

final _burmese = RegExp(r'[\u1000-\u109f]');

String tr(String source) => trFormat(source, const []);

/// Localizes validation messages, including common Laravel responses. Unknown
/// messages use a translated fallback when they are in the other language.
String? localizedValidationError(String? source) {
  if (source == null || source.isEmpty) return null;
  if (messageLookups.containsKey(source)) return tr(source);
  final lower = source.toLowerCase();
  if (lower.contains('email') && lower.contains('already been taken')) {
    return TranslationRuntime.messages.emailAlreadyRegistered;
  }
  if (lower.contains('must be a valid email')) {
    return TranslationRuntime.messages.enterAValidEmailAddress;
  }
  if (lower.contains('field is required')) {
    return TranslationRuntime.messages.thisFieldIsRequired;
  }
  final sourceIsBurmese = _burmese.hasMatch(source);
  final targetIsBurmese = TranslationRuntime.locale.languageCode == 'my';
  return sourceIsBurmese == targetIsBurmese
      ? source
      : TranslationRuntime.messages.checkThisInformation;
}

String trFormat(String source, List<Object?> arguments) {
  final isBurmese = _burmese.hasMatch(source);
  final targetIsBurmese = TranslationRuntime.locale.languageCode == 'my';
  if (TranslationRuntime.initialized && isBurmese != targetIsBurmese) {
    final lookup = messageLookups[source];
    if (lookup != null) return lookup(TranslationRuntime.messages, arguments);
  }
  var result = source;
  for (var i = 0; i < arguments.length; i++) {
    result = result.replaceAll('{p$i}', arguments[i].toString());
  }
  return result;
}

/// Register the widget with Flutter's localization inherited scope.
void watchLocale(BuildContext context) {
  Localizations.maybeLocaleOf(context);
}

String localized(BuildContext context, String source) {
  watchLocale(context);
  return tr(source);
}

String displayDate(BuildContext context, String source) {
  final date = DateTime.tryParse(source);
  if (date == null) return source;
  return MaterialLocalizations.of(context).formatMediumDate(date.toLocal());
}

String displayNumber(num value) {
  final locale = TranslationRuntime.initialized
      ? TranslationRuntime.locale.languageCode
      : 'en';
  return NumberFormat.decimalPattern(locale).format(value);
}
