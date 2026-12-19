import 'package:flutter_test/flutter_test.dart';
import 'package:dhamma_school_foundation/features/notifications/domain/entities/notification_models.dart';

void main() {
  test('unknown notices do not expose certificate actions', () {
    final notice = DonationNotice.fromJson({
      'id': 'abc',
      'created_at': '2026-12-15T00:00:00Z',
      'read_at': null,
      'data': {
        'type': 'other',
        'status': 'approved',
        'certificate_url': 'https://example.test',
      },
    });
    expect(notice.isApproved, isFalse);
    expect(notice.unread, isTrue);
  });

  test('signed links require an exact trusted origin', () {
    expect(
      trustedNoticeUrl(
        'https://example.test/a?signature=x',
        'https://example.test',
      ),
      isNotNull,
    );
    expect(
      trustedNoticeUrl('https://example.test.evil/a', 'https://example.test'),
      isNull,
    );
    expect(
      trustedNoticeUrl('https://user@example.test/a', 'https://example.test'),
      isNull,
    );
  });
}
