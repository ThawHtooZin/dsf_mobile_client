import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../models/home_preview_content.dart';
import 'home_content_card.dart';

class HomePreviewSectionWidget extends StatelessWidget {
  const HomePreviewSectionWidget({
    required this.section,
    required this.items,
    super.key,
  });

  final HomePreviewSection section;
  final List<HomePreviewItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: ValueKey('home-section-${section.name}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                section.label,
                style: const TextStyle(
                  color: DsfColors.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Text(
              'အားလုံး ›',
              style: TextStyle(
                color: DsfColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: DsfSpacing.sm),
        if (items.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(DsfSpacing.lg),
              child: Text(
                HomePreviewContent.emptyMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: DsfColors.mutedText),
              ),
            ),
          )
        else if (section == HomePreviewSection.shop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = 0; index < items.length; index++) ...[
                if (index > 0) const SizedBox(width: DsfSpacing.sm),
                Expanded(child: HomeContentCard(item: items[index])),
              ],
            ],
          )
        else
          Column(
            children: [
              for (final item in items) ...[
                HomeContentCard(item: item),
                if (item != items.last) const SizedBox(height: DsfSpacing.sm),
              ],
            ],
          ),
      ],
    );
  }
}
