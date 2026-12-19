import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => TranslationRuntime.locale = const Locale('my'));

  test('validation messages follow the selected language', () {
    TranslationRuntime.locale = const Locale('en');
    expect(
      localizedValidationError('မဖြစ်မနေ ဖြည့်သွင်းပါ။'),
      'This field is required.',
    );
    expect(
      localizedValidationError('The email has already been taken.'),
      'This email is already registered.',
    );
    TranslationRuntime.locale = const Locale('my');
    expect(
      localizedValidationError('The email has already been taken.'),
      TranslationRuntime.messages.emailAlreadyRegistered,
    );
    expect(
      localizedValidationError('An unknown server message'),
      TranslationRuntime.messages.checkThisInformation,
    );
    expect(localizedValidationError(null), isNull);
  });
}
