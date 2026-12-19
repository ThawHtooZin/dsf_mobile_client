import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dhamma_school_foundation/features/school_registration/presentation/providers/school_registration_provider.dart';

void main() {
  test('adding classes retains previous values and caps at 100', () {
    final controller = SchoolRegistrationController();
    final container = ProviderContainer(
      overrides: [schoolRegistrationProvider.overrideWith(() => controller)],
    );
    addTearDown(container.dispose);
    final notifier = container.read(schoolRegistrationProvider.notifier);
    notifier.updateRow(0, 'className', 'Grade 1');
    for (var i = 0; i < 110; i++) {
      notifier.addRow();
    }
    final draft = container.read(schoolRegistrationProvider).draft;
    expect(draft.rows, hasLength(100));
    expect(draft.rows.first.className, 'Grade 1');
  });
}
