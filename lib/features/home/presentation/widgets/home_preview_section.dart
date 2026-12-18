import 'package:dsf_mobile_client/core/navigation/page_links.dart';
import 'package:dsf_mobile_client/core/navigation/main_tab_shell.dart';
import 'package:dsf_mobile_client/core/localization/translations.dart';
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
    required this.onShopRetry,
    required this.announcements,
    required this.activities,
    required this.onAnnouncementRetry,
    required this.onActivityRetry,
    super.key,
  });

  final HomePreviewSection section;
  final List<HomePreviewItem> items;
  final AsyncValue<List<ShopItem>> shopItems;
  final VoidCallback onShopRetry;
  final AsyncValue<List<Announcement>> announcements;
  final AsyncValue<List<Activity>> activities;
  final VoidCallback onAnnouncementRetry;
  final VoidCallback onActivityRetry;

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
            error: (error, stackTrace) => Card(
              child: Padding(
                padding: const EdgeInsets.all(DsfSpacing.md),
                child: Column(
                  children: [
                    Text(
                      tr("Shop items are unavailable right now."),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: DsfColors.mutedText),
                    ),
                    TextButton(
                      onPressed: onShopRetry,
                      child: Text(tr("Retry")),
                    ),
                  ],
                ),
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
            error: (error, stackTrace) =>
                PublicContentError(error: error, onRetry: onAnnouncementRetry),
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
            error: (error, stackTrace) =>
                PublicContentError(error: error, onRetry: onActivityRetry),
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

class _ShopItemsCarousel extends StatelessWidget {
  const _ShopItemsCarousel({required this.items});

  final List<ShopItem> items;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = DsfSpacing.sm;
        final cardWidth = items.length == 1
            ? constraints.maxWidth
            : (constraints.maxWidth - spacing) / 2;
        final cards = [
          for (final item in items)
            SizedBox(
              width: cardWidth,
              child: _ShopItemCard(item: item),
            ),
        ];

        if (items.length <= 2) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = 0; index < cards.length; index++) ...[
                if (index > 0) const SizedBox(width: spacing),
                cards[index],
              ],
            ],
          );
        }

        return SingleChildScrollView(
          key: const ValueKey('home-shop-carousel'),
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = 0; index < cards.length; index++) ...[
                if (index > 0) const SizedBox(width: spacing),
                cards[index],
              ],
            ],
          ),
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
