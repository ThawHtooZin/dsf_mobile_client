import 'package:dhamma_school_foundation/core/navigation/page_links.dart';
import 'package:dhamma_school_foundation/core/navigation/main_tab_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../ecommerce/presentation/providers/ecommerce_providers.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../models/home_preview_content.dart';
import '../providers/home_content_providers.dart';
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
    final announcements = ref.watch(homeAnnouncementsProvider);
    final activities = ref.watch(homeActivitiesProvider);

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
                child: RefreshIndicator.adaptive(
                  onRefresh: () => _refreshHome(ref),
                  child: SingleChildScrollView(
                    key: const ValueKey('home-content-scroll'),
                    physics: const AlwaysScrollableScrollPhysics(),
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
                            announcements: announcements,
                            activities: activities,
                          ),
                        ],
                      ],
                    ),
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

Future<void> _refreshHome(WidgetRef ref) async {
  await Future.wait<void>([
    _finishRefresh(ref.refresh(shopItemsProvider.future)),
    ref.read(homeAnnouncementsProvider.notifier).refresh(),
    ref.read(homeActivitiesProvider.notifier).refresh(),
    ref.read(notificationInboxProvider.notifier).refresh(),
  ]);
}

Future<void> _finishRefresh(Future<Object?> request) async {
  try {
    await request;
  } catch (_) {
    // Each section displays its own unavailable state.
  }
}
