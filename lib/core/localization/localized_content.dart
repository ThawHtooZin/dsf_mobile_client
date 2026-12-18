import 'package:flutter/widgets.dart';

/// Resolve optional API-supplied translations without modifying source content.
String localizedContent({
  required String original,
  required Locale locale,
  Map<String, String?> variants = const {},
}) {
  final value = variants[locale.languageCode];
  return value != null && value.trim().isNotEmpty ? value : original;
}
