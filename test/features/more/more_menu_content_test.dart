import 'package:dhamma_school_foundation/features/more/presentation/models/more_menu_content.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('More lists announcements below activities and omits shop links', () {
    final groups = MoreMenuContent.preview.groups;

    expect(groups.map((group) => group.id), [
      'learn',
      'training',
      'info',
      'donations',
    ]);
    expect(groups[1].items.map((item) => item.id), [
      'school-registration',
      'tot',
      'student-videos',
      'teacher-videos',
    ]);
    expect(groups[2].items.map((item) => item.routePath), [
      '/activities',
      '/announcements',
    ]);
    expect(groups[3].items.map((item) => item.routePath), [
      '/donate',
      '/contact-us',
    ]);
    final paths = groups
        .expand((group) => group.items)
        .map((item) => item.routePath);
    expect(paths.where({'/shop', '/cart', '/orders'}.contains), isEmpty);
  });

  test('school registration requires a resolved signed-in session', () {
    for (final session in [
      (signedIn: false, ready: true),
      (signedIn: false, ready: false),
      (signedIn: true, ready: false),
    ]) {
      final items = MoreMenuContent.preview
          .forSession(isLoggedIn: session.signedIn, authReady: session.ready)
          .groups
          .expand((group) => group.items);
      expect(items.any((item) => item.id == 'school-registration'), isFalse);
    }

    final items = MoreMenuContent.preview
        .forSession(isLoggedIn: true)
        .groups
        .expand((group) => group.items);
    expect(
      items.firstWhere((item) => item.id == 'school-registration').routePath,
      '/training/school-registration',
    );
  });
}
