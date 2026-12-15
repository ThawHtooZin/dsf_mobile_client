import 'package:flutter/material.dart';

@immutable
class MoreMenuContent {
  const MoreMenuContent({required this.groups});

  static const preview = MoreMenuContent(
    groups: [
      MoreMenuGroup(
        id: 'learn',
        heading: 'LEARN',
        items: [
          MoreMenuItem(
            id: 'publications',
            label: 'Magazines & Journals',
            icon: Icons.auto_stories_outlined,
            routePath: '/media/publications',
          ),
          MoreMenuItem(
            id: 'grade-songs',
            label: 'Songs by Grade',
            icon: Icons.library_music_outlined,
            routePath: '/media/grade-songs',
          ),
          MoreMenuItem(
            id: 'dhamma-songs',
            label: 'Dhamma School Songs',
            icon: Icons.music_video_outlined,
            routePath: '/media/dhamma-songs',
          ),
          MoreMenuItem(
            id: 'dhamma',
            label: 'ဓမ္မဗဟုသုတ',
            icon: Icons.local_fire_department_outlined,
          ),
          MoreMenuItem(
            id: 'videos',
            label: 'ဗီဒီယို',
            icon: Icons.video_library_outlined,
          ),
          MoreMenuItem(
            id: 'books',
            label: 'စာအုပ်',
            icon: Icons.menu_book_outlined,
          ),
        ],
      ),
      MoreMenuGroup(
        id: 'training',
        heading: 'TRAINING',
        items: [
          MoreMenuItem(
            id: 'school-registration',
            label: 'ကျောင်းမှတ်ပုံတင်',
            icon: Icons.app_registration_outlined,
            routePath: '/training/school-registration',
          ),
          MoreMenuItem(
            id: 'tot',
            label: 'ToT',
            icon: Icons.school_outlined,
            routePath: '/training/tot',
          ),
          MoreMenuItem(
            id: 'student-videos',
            label: 'Student Teaching Videos',
            icon: Icons.video_library_outlined,
            routePath: '/training/student-videos',
          ),
          MoreMenuItem(
            id: 'teacher-videos',
            label: 'Teacher Training Videos',
            icon: Icons.play_lesson_outlined,
            routePath: '/training/teacher-videos',
          ),
        ],
      ),
      MoreMenuGroup(
        id: 'shop',
        heading: 'SHOP',
        items: [
          MoreMenuItem(
            id: 'donate',
            label: 'လှူဒါန်းရန်',
            icon: Icons.volunteer_activism_outlined,
            routePath: '/donate',
          ),
          MoreMenuItem(
            id: 'shop',
            label: 'Shop',
            icon: Icons.storefront_outlined,
            routePath: '/shop',
          ),
          MoreMenuItem(
            id: 'cart',
            label: 'Cart',
            icon: Icons.shopping_cart_outlined,
            routePath: '/cart',
          ),
          MoreMenuItem(
            id: 'orders',
            label: 'အော်ဒါများ',
            icon: Icons.receipt_long_outlined,
            routePath: '/orders',
          ),
        ],
      ),
      MoreMenuGroup(
        id: 'account',
        heading: 'ACCOUNT',
        items: [
          MoreMenuItem(
            id: 'sign-in',
            label: 'အကောင့် ဝင်ရန်',
            icon: Icons.login_outlined,
            routePath: '/sign-in',
          ),
          MoreMenuItem(
            id: 'profile',
            label: 'ပရိုဖိုင်',
            icon: Icons.badge_outlined,
            routePath: '/profile',
          ),
          MoreMenuItem(
            id: 'notifications',
            label: 'အသိပေးချက်',
            icon: Icons.notifications_outlined,
            routePath: '/notifications',
          ),
        ],
      ),
      MoreMenuGroup(
        id: 'info',
        heading: 'INFO',
        items: [
          MoreMenuItem(
            id: 'announcements',
            label: 'ကြေညာချက်များ',
            icon: Icons.campaign_outlined,
            routePath: '/announcements',
          ),
          MoreMenuItem(
            id: 'activities',
            label: 'လုပ်ဆောင်ချက်များ',
            icon: Icons.event_note_outlined,
            routePath: '/activities',
          ),
        ],
      ),
      MoreMenuGroup(
        id: 'aboutDsf',
        heading: 'ABOUT DSF',
        items: [
          MoreMenuItem(id: 'about', label: 'မိတ်ဆက်', icon: Icons.info_outline),
          MoreMenuItem(
            id: 'contact',
            label: 'ဆက်သွယ်ရန်နှင့် တည်နေရာ',
            icon: Icons.language_outlined,
          ),
          MoreMenuItem(
            id: 'privacy',
            label: 'လုံခြုံရေး မူဝါဒ',
            icon: Icons.shield_outlined,
          ),
          MoreMenuItem(
            id: 'terms',
            label: 'အသုံးပြုမှု စည်းမျဉ်းများ',
            icon: Icons.gavel_outlined,
          ),
        ],
      ),
    ],
  );

  final List<MoreMenuGroup> groups;

  MoreMenuContent forSession({
    required bool isLoggedIn,
    required int cartItemCount,
    bool authReady = true,
    int? notificationCount,
    bool hasUnreadNotifications = false,
  }) {
    return MoreMenuContent(
      groups: [
        for (final group in groups)
          MoreMenuGroup(
            id: group.id,
            heading: group.heading,
            items: [
              for (final item in group.items)
                if ((item.id != 'orders' || isLoggedIn) &&
                    (item.id != 'profile' || isLoggedIn) &&
                    (item.id != 'sign-in' || !isLoggedIn) &&
                    (authReady ||
                        !{'sign-in', 'profile', 'orders'}.contains(item.id)))
                  MoreMenuItem(
                    id: item.id,
                    label: item.label,
                    icon: item.icon,
                    routePath: item.routePath,
                    showBadgeDot:
                        item.id == 'notifications' &&
                        hasUnreadNotifications &&
                        notificationCount == null,
                    badgeCount: item.id == 'notifications'
                        ? (notificationCount != null && notificationCount > 0
                              ? notificationCount
                              : null)
                        : item.id == 'cart'
                        ? (cartItemCount > 0 ? cartItemCount : null)
                        : item.badgeCount,
                  ),
            ],
          ),
      ].where((group) => group.items.isNotEmpty).toList(),
    );
  }
}

@immutable
class MoreMenuGroup {
  const MoreMenuGroup({
    required this.id,
    required this.heading,
    required this.items,
  });

  final String id;
  final String heading;
  final List<MoreMenuItem> items;
}

@immutable
class MoreMenuItem {
  const MoreMenuItem({
    required this.id,
    required this.label,
    required this.icon,
    this.badgeCount,
    this.showBadgeDot = false,
    this.routePath,
  });

  final String id;
  final String label;
  final IconData icon;
  final int? badgeCount;
  final bool showBadgeDot;
  final String? routePath;
}
