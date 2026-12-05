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
        id: 'account',
        heading: 'ACCOUNT',
        items: [
          MoreMenuItem(
            id: 'sign-in',
            label: 'အကောင့် ဝင်ရန်',
            icon: Icons.login_outlined,
          ),
          MoreMenuItem(
            id: 'profile',
            label: 'ပရိုဖိုင်',
            icon: Icons.badge_outlined,
          ),
          MoreMenuItem(
            id: 'notifications',
            label: 'အသိပေးချက်',
            icon: Icons.inventory_2_outlined,
            badgeCount: 5,
          ),
          MoreMenuItem(
            id: 'orders',
            label: 'အော်ဒါများ',
            icon: Icons.receipt_long_outlined,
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
  });

  final String id;
  final String label;
  final IconData icon;
  final int? badgeCount;
}
