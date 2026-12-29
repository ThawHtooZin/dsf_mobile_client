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
        id: 'info',
        heading: 'INFO',
        items: [
          MoreMenuItem(
            id: 'activities',
            label: 'လုပ်ဆောင်ချက်များ',
            icon: Icons.event_note_outlined,
            routePath: '/activities',
          ),
          MoreMenuItem(
            id: 'announcements',
            label: 'ကြေညာချက်များ',
            icon: Icons.campaign_outlined,
            routePath: '/announcements',
          ),
        ],
      ),
      MoreMenuGroup(
        id: 'donations',
        heading: null,
        items: [
          MoreMenuItem(
            id: 'donate',
            label: 'လှူဒါန်းရန်',
            icon: Icons.volunteer_activism_outlined,
            routePath: '/donate',
          ),
          MoreMenuItem(
            id: 'contact-us',
            label: 'ဆက်သွယ်ရန်',
            icon: Icons.contact_support_outlined,
            routePath: '/contact-us',
          ),
        ],
      ),
    ],
  );

  final List<MoreMenuGroup> groups;

  MoreMenuContent forSession({
    required bool isLoggedIn,
    bool authReady = true,
  }) {
    return MoreMenuContent(
      groups: [
        for (final group in groups)
          MoreMenuGroup(
            id: group.id,
            heading: group.heading,
            items: [
              for (final item in group.items)
                if (item.id != 'school-registration' ||
                    (authReady && isLoggedIn))
                  item,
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
  final String? heading;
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
