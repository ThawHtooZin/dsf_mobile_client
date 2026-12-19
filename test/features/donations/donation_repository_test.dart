import 'package:flutter_test/flutter_test.dart';
import 'package:dhamma_school_foundation/features/donations/domain/entities/donation_models.dart';

void main() {
  test('validates amount and required slip', () {
    final draft = DonationDraft(
      name: 'Donor',
      email: 'a@example.com',
      amount: '0',
    );
    expect(draft.validate(), contains('amount'));
    expect(draft.validate(), contains('slip'));
    expect(draft.validate(), contains('method'));
  });

  test('request identifiers are UUID v4', () {
    expect(
      newDonationKey(),
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
  });
}
