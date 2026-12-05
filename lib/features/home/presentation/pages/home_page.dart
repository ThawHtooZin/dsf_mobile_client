import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../models/home_preview_content.dart';
import '../providers/home_preview_provider.dart';
import '../widgets/home_bottom_navigation.dart';
import '../widgets/home_header.dart';
import '../widgets/home_hero_banner.dart';
import '../widgets/home_preview_section.dart';
import '../widgets/home_shortcut_grid.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(homePreviewContentProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: DsfColors.primary,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: Column(
          children: [
            const HomeHeader(),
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
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: const HomeBottomNavigation(),
      ),
    );
  }
}
