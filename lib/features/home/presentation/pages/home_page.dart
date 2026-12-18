import 'package:dsf_mobile_client/core/navigation/page_links.dart';
import 'package:dsf_mobile_client/core/navigation/main_tab_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../ecommerce/presentation/providers/ecommerce_providers.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../../public_content/presentation/providers/public_content_providers.dart';
import '../models/home_preview_content.dart';
import '../providers/home_preview_provider.dart';
import '../widgets/home_bottom_navigation.dart';
import '../widgets/home_header.dart';
import '../widgets/home_hero_banner.dart';
import '../widgets/home_preview_section.dart';
import '../widgets/home_shortcut_grid.dart';
import '../widgets/tab_swipe_region.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(homePreviewContentProvider);
    final inbox = ref.watch(notificationInboxProvider);
    final shopItems = ref.watch(shopItemsProvider);
    final announcements = ref.watch(announcementPreviewProvider);
    final activities = ref.watch(activityPreviewProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: DsfColors.primary,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: TabSwipeRegion(
        onSwipeLeft: () => MainTabs.shop(context),
        child: Scaffold(
          body: Column(
            children: [
              HomeHeader(
                unreadCount: inbox.unreadCount,
                hasUnread: inbox.hasUnread,
                onNotificationsTap: () =>
                    PageLinks.open(context, '/notifications'),
              ),
              Expanded(
                child: SingleChildScrollView(
                  key: const ValueKey('home-content-scroll'),
                  padding: const EdgeInsets.fromLTRB(
                    DsfSpacing.sm,
                    DsfSpacing.sm,
                    DsfSpacing.sm,
                    DsfSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const HomeHeroBanner(),
                      const SizedBox(height: DsfSpacing.md),
                      HomeShortcutGrid(shortcuts: content.shortcuts),
                      const SizedBox(height: DsfSpacing.xl),
                      for (
                        var index = 0;
                        index < HomePreviewSection.values.length;
                        index++
                      ) ...[
                        if (index > 0) const SizedBox(height: DsfSpacing.lg),
                        HomePreviewSectionWidget(
                          section: HomePreviewSection.values[index],
                          items: content.itemsFor(
                            HomePreviewSection.values[index],
                          ),
                          shopItems: shopItems,
                          onShopRetry: () => ref.invalidate(shopItemsProvider),
                          announcements: announcements,
                          activities: activities,
                          onAnnouncementRetry: () =>
                              ref.invalidate(announcementPreviewProvider),
                          onActivityRetry: () =>
                              ref.invalidate(activityPreviewProvider),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: HomeBottomNavigation(
            onTap: (index) {
              if (index == 0) {
                MainTabs.home(context);
              } else if (index == 1) {
                MainTabs.shop(context);
              }
            },
          ),
        ),
      ),
    );
  }
}
