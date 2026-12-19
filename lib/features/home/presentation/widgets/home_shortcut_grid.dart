import 'package:dhamma_school_foundation/core/navigation/page_links.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../models/home_preview_content.dart';

class HomeShortcutGrid extends StatelessWidget {
  const HomeShortcutGrid({required this.shortcuts, super.key});

  final List<HomeShortcut> shortcuts;

  static const _icons = {
    'donate': Icons.volunteer_activism_outlined,
    'shop': Icons.storefront_outlined,
    'tot': Icons.school_outlined,
    'media': Icons.play_circle_outline,
  };

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: shortcuts.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: DsfSpacing.sm,
        mainAxisSpacing: DsfSpacing.sm,
        mainAxisExtent: 80 * textScale,
      ),
      itemBuilder: (context, index) {
        final shortcut = shortcuts[index];
        return Card(
          key: ValueKey('home-shortcut-${shortcut.id}'),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => PageLinks.open(context, shortcut.routePath),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DsfSpacing.xs,
                vertical: DsfSpacing.xs,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: DsfColors.primary.withValues(alpha: 0.08),
                    child: Icon(
                      _icons[shortcut.id] ?? Icons.circle_outlined,
                      size: 19,
                      color: DsfColors.primary,
                    ),
                  ),
                  const SizedBox(height: DsfSpacing.xs),
                  Text(
                    shortcut.id == 'shop' &&
                            TranslationRuntime.locale.languageCode == 'en'
                        ? 'Shop'
                        : tr(shortcut.label),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: DsfTypography.smallLabel,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
