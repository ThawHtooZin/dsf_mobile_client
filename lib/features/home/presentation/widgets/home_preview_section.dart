import 'package:dhamma_school_foundation/core/navigation/page_links.dart';
import 'package:dhamma_school_foundation/core/navigation/main_tab_shell.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../ecommerce/domain/entities/commerce_models.dart';
import '../../../ecommerce/presentation/widgets/ecommerce_widgets.dart';
import '../../../public_content/domain/entities/public_content_models.dart';
import '../../../public_content/presentation/widgets/public_content_preview_cards.dart';
import '../../../public_content/presentation/widgets/public_content_state_widgets.dart';
import '../models/home_preview_content.dart';

class HomePreviewSectionWidget extends StatelessWidget {
  const HomePreviewSectionWidget({
    required this.section,
    required this.items,
    required this.shopItems,
    required this.announcements,
    required this.activities,
    super.key,
  });

  final HomePreviewSection section;
  final List<HomePreviewItem> items;
  final AsyncValue<List<ShopItem>> shopItems;
  final AsyncValue<List<Announcement>> announcements;
  final AsyncValue<List<Activity>> activities;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Column(
      key: ValueKey('home-section-${section.name}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                tr(section.label),
                style: const TextStyle(
                  color: DsfColors.text,
                  fontSize: DsfTypography.body,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (section == HomePreviewSection.shop)
              TextButton(
                key: const ValueKey('home-section-shop-see-all'),
                onPressed: () => MainTabs.shop(context),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: DsfSpacing.xs,
                  ),
                ),
                child: Text(tr("အားလုံး ›")),
              )
            else if (section == HomePreviewSection.news)
              TextButton(
                key: const ValueKey('home-section-announcements-see-all'),
                onPressed: () => PageLinks.open(context, '/announcements'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: DsfSpacing.xs,
                  ),
                ),
                child: Text(tr("အားလုံး ›")),
              )
            else
              TextButton(
                key: const ValueKey('home-section-activities-see-all'),
                onPressed: () => PageLinks.open(context, '/activities'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: DsfSpacing.xs,
                  ),
                ),
                child: Text(tr("အားလုံး ›")),
              ),
          ],
        ),
        const SizedBox(height: DsfSpacing.sm),
        if (section == HomePreviewSection.shop)
          shopItems.when(
            loading: () => const SizedBox(
              height: 128,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stackTrace) => const Card(
              child: _HomeContentError(
                message: 'Shop items are unavailable right now.',
              ),
            ),
            data: (shopItems) => shopItems.isEmpty
                ? Card(
                    child: Padding(
                      padding: EdgeInsets.all(DsfSpacing.lg),
                      child: Text(
                        tr("Available items will appear here."),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: DsfColors.mutedText),
                      ),
                    ),
                  )
                : _ShopItemsCarousel(items: shopItems),
          )
        else if (section == HomePreviewSection.news)
          announcements.when(
            loading: () => const SizedBox(
              height: 128,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stackTrace) => const _HomeContentError(),
            data: (items) => items.isEmpty
                ? PublicContentEmpty(
                    title: tr("Announcements"),
                    message: tr("No announcements are available."),
                  )
                : Column(
                    children: [
                      for (final item in items.take(3)) ...[
                        AnnouncementPreviewCard(item: item),
                        if (item != items.take(3).last)
                          const SizedBox(height: DsfSpacing.sm),
                      ],
                    ],
                  ),
          )
        else
          activities.when(
            loading: () => const SizedBox(
              height: 128,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stackTrace) => const _HomeContentError(),
            data: (items) => items.isEmpty
                ? PublicContentEmpty(
                    title: tr("Activities"),
                    message: tr("No activities are available."),
                  )
                : Column(
                    children: [
                      for (final item in items.take(3)) ...[
                        ActivityPreviewCard(item: item),
                        if (item != items.take(3).last)
                          const SizedBox(height: DsfSpacing.sm),
                      ],
                    ],
                  ),
          ),
      ],
    );
  }
}

class _HomeContentError extends StatelessWidget {
  const _HomeContentError({this.message = 'Currently unavailable'});

  final String message;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Padding(
      padding: const EdgeInsets.all(DsfSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined, size: 38),
          const SizedBox(height: DsfSpacing.md),
          Text(
            tr(message),
            textAlign: TextAlign.center,
            style: const TextStyle(color: DsfColors.mutedText),
          ),
        ],
      ),
    );
  }
}

class _ShopItemsCarousel extends StatelessWidget {
  const _ShopItemsCarousel({required this.items});

  final List<ShopItem> items;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = DsfSpacing.sm;
        final width = constraints.maxWidth;
        final count = items.length;
        // Leave part of the next card visible on narrow screens.
        final cardWidth = count == 1
            ? width
            : ((width - spacing * (count == 2 ? 1 : 2)) /
                      (count == 2 ? 1.65 : 2.25))
                  .clamp(width < 120 ? width : 120.0, 260.0)
                  .toDouble();
        final cards = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var index = 0; index < count; index++) ...[
              if (index > 0) const SizedBox(width: spacing),
              SizedBox(
                width: cardWidth,
                child: _ShopItemCard(item: items[index]),
              ),
            ],
          ],
        );
        final contentWidth = count * cardWidth + (count - 1) * spacing;
        if (contentWidth <= width) return cards;

        return SingleChildScrollView(
          key: const ValueKey('home-shop-carousel'),
          scrollDirection: Axis.horizontal,
          child: cards,
        );
      },
    );
  }
}

class _ShopItemCard extends StatelessWidget {
  const _ShopItemCard({required this.item});

  final ShopItem item;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Card(
      key: ValueKey('home-card-${item.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => PageLinks.open(context, '/shop/items/${item.id}'),
        child: Padding(
          padding: const EdgeInsets.all(DsfSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 1.25,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(DsfRadii.card),
                  child: ItemImage(
                    key: ValueKey('home-image-${item.id}'),
                    url: item.imageUrl,
                  ),
                ),
              ),
              const SizedBox(height: DsfSpacing.sm),
              Text(
                item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: DsfColors.primary,
                  fontSize: DsfTypography.smallLabel,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: DsfSpacing.xs),
              Text(
                formatMmk(item.price),
                style: const TextStyle(
                  color: DsfColors.primary,
                  fontSize: DsfTypography.label,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
