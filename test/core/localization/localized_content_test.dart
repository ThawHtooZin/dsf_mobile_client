import 'package:dhamma_school_foundation/core/localization/localized_content.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses the selected variant and falls back to the original', () {
    const variants = {'en': 'Announcement', 'my': 'ကြေညာချက်'};
    expect(
      localizedContent(
        original: 'Source',
        locale: const Locale('my'),
        variants: variants,
      ),
      'ကြေညာချက်',
    );
    expect(
      localizedContent(
        original: 'Source',
        locale: const Locale('en'),
        variants: {'en': '  '},
      ),
      'Source',
    );
    expect(
      localizedContent(original: 'Source', locale: const Locale('en')),
      'Source',
    );
  });
}
