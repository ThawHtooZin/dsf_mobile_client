import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
            if (section == HomePreviewSection.shop)
              TextButton(
                key: const ValueKey('home-section-shop-see-all'),
                onPressed: () => context.go('/shop'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: DsfSpacing.xs,
                  ),
                ),
                child: const Text('အားလုံး ›'),
              )
            else if (section == HomePreviewSection.news)
              TextButton(
                key: const ValueKey('home-section-announcements-see-all'),
                onPressed: () => context.push('/announcements'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: DsfSpacing.xs,
                  ),
                ),
                child: const Text('အားလုံး ›'),
              )
            else
              TextButton(
                key: const ValueKey('home-section-activities-see-all'),
                onPressed: () => context.push('/activities'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: DsfSpacing.xs,
                  ),
                ),
                child: const Text('အားလုံး ›'),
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
                    const Text(
                      'Shop items are unavailable right now.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: DsfColors.mutedText),
                    ),
                    TextButton(
                      onPressed: onShopRetry,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
            data: (shopItems) => shopItems.isEmpty
                ? const Card(
                    child: Padding(
                      padding: EdgeInsets.all(DsfSpacing.lg),
                      child: Text(
                        'Available items will appear here.',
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
                ? const PublicContentEmpty(
                    title: 'Announcements',
                    message: 'No announcements are available.',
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
                ? const PublicContentEmpty(
                    title: 'Activities',
                    message: 'No activities are available.',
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
    return Card(
      key: ValueKey('home-card-${item.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/shop/items/${item.id}'),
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
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: DsfSpacing.xs),
              Text(
                formatMmk(item.price),
                style: const TextStyle(
                  color: DsfColors.primary,
                  fontSize: 14,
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
