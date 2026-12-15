import 'package:dsf_mobile_client/features/more/presentation/models/more_menu_content.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('More preview places Orders directly below Cart', () {
    final groups = MoreMenuContent.preview.groups;

    expect(
      groups.map((group) => group.id),
      orderedEquals([
        'learn',
        'training',
        'shop',
        'account',
        'info',
        'aboutDsf',
      ]),
    );
    expect(
      groups.map((group) => group.heading),
      orderedEquals([
        'LEARN',
        'TRAINING',
        'SHOP',
        'ACCOUNT',
        'INFO',
        'ABOUT DSF',
      ]),
    );
    expect(
      groups.map((group) => group.items.length),
      orderedEquals([6, 4, 4, 3, 2, 4]),
    );
    expect(
      groups[1].items.map((item) => item.id),
      orderedEquals([
        'school-registration',
        'tot',
        'student-videos',
        'teacher-videos',
      ]),
    );
    expect(
      groups[1].items.map((item) => item.routePath),
      orderedEquals([
        '/training/school-registration',
        '/training/tot',
        '/training/student-videos',
        '/training/teacher-videos',
      ]),
    );
    expect(
      groups[2].items.map((item) => item.id),
      orderedEquals(['donate', 'shop', 'cart', 'orders']),
    );
    expect(
      groups[4].items.map((item) => item.id),
      orderedEquals(['announcements', 'activities']),
    );
    expect(
      groups[4].items.map((item) => item.label),
      orderedEquals(['ကြေညာချက်များ', 'လုပ်ဆောင်ချက်များ']),
    );
    expect(
      groups[4].items.map((item) => item.routePath),
      orderedEquals(['/announcements', '/activities']),
    );
    expect(
      groups
          .expand((group) => group.items)
          .every((item) => item.label.isNotEmpty),
      isTrue,
    );
  });

  test('guest menus hide Orders and show the confirmed cart count', () {
    final guest = MoreMenuContent.preview.forSession(
      isLoggedIn: false,
      cartItemCount: 3,
    );
    final guestItems = guest.groups.expand((group) => group.items);

    expect(guestItems.any((item) => item.id == 'orders'), isFalse);
    expect(
      guestItems.firstWhere((item) => item.id == 'shop').routePath,
      '/shop',
    );
    expect(guestItems.firstWhere((item) => item.id == 'cart').badgeCount, 3);

    final authenticated = MoreMenuContent.preview.forSession(
      isLoggedIn: true,
      cartItemCount: 0,
    );
    expect(
      authenticated.groups
          .expand((group) => group.items)
          .any((item) => item.id == 'orders'),
      isTrue,
    );
    final accountItems = authenticated.groups
        .firstWhere((group) => group.id == 'account')
        .items;
    expect(accountItems.any((item) => item.id == 'sign-in'), isFalse);
    expect(
      accountItems.firstWhere((item) => item.id == 'profile').routePath,
      '/profile',
    );
    expect(guestItems.any((item) => item.id == 'profile'), isFalse);
  });

  test('notification badges reflect the session inbox state', () {
    final preview = MoreMenuContent.preview.groups
        .expand((group) => group.items)
        .firstWhere((item) => item.id == 'notifications');
    expect(preview.badgeCount, isNull);

    final session = MoreMenuContent.preview.forSession(
      isLoggedIn: true,
      cartItemCount: 0,
      notificationCount: 3,
      hasUnreadNotifications: true,
    );
    final notification = session.groups
        .expand((group) => group.items)
        .firstWhere((item) => item.id == 'notifications');
    expect(notification.routePath, '/notifications');
    expect(notification.badgeCount, 3);

    final partial = MoreMenuContent.preview
        .forSession(
          isLoggedIn: true,
          cartItemCount: 0,
          hasUnreadNotifications: true,
        )
        .groups
        .expand((group) => group.items)
        .firstWhere((item) => item.id == 'notifications');
    expect(partial.showBadgeDot, isTrue);
  });
}
