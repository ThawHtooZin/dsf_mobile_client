import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../../shared/widgets/dsf_asset_image.dart';
import '../models/home_preview_content.dart';

class HomeContentCard extends StatelessWidget {
  const HomeContentCard({required this.item, super.key});

  final HomePreviewItem item;

  @override
  Widget build(BuildContext context) {
    if (item.section == HomePreviewSection.shop) {
      return _ShopCard(item: item);
    }

    return Card(
      key: ValueKey('home-card-${item.id}'),
      child: Padding(
        padding: const EdgeInsets.all(DsfSpacing.sm),
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: AspectRatio(
                aspectRatio: 1.5,
                child: DsfAssetImage(
                  key: ValueKey('home-image-${item.id}'),
                  assetName: item.imageAsset,
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: BorderRadius.circular(DsfRadii.card),
                  semanticLabel: item.title,
                ),
              ),
            ),
            const SizedBox(width: DsfSpacing.sm),
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: DsfColors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  if (item.summary != null) ...[
                    const SizedBox(height: DsfSpacing.xs),
                    Text(
                      item.summary!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: DsfColors.mutedText,
                        fontSize: 10,
                        height: 1.25,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopCard extends StatelessWidget {
  const _ShopCard({required this.item});

  final HomePreviewItem item;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: ValueKey('home-card-${item.id}'),
      child: Padding(
        padding: const EdgeInsets.all(DsfSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1.25,
              child: DsfAssetImage(
                key: ValueKey('home-image-${item.id}'),
                assetName: item.imageAsset,
                width: double.infinity,
                height: double.infinity,
                borderRadius: BorderRadius.circular(DsfRadii.card),
                semanticLabel: item.title,
              ),
            ),
            const SizedBox(height: DsfSpacing.sm),
            Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: DsfColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                height: 1.25,
              ),
            ),
            if (item.priceLabel case final priceLabel?) ...[
              const SizedBox(height: DsfSpacing.xs),
              Text(
                priceLabel,
                style: const TextStyle(
                  color: DsfColors.primary,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: DsfSpacing.sm),
            DecoratedBox(
              decoration: BoxDecoration(
                color: DsfColors.background,
                borderRadius: BorderRadius.circular(DsfRadii.card),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: DsfSpacing.xs),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add, size: 15, color: DsfColors.primary),
                    SizedBox(width: DsfSpacing.xs),
                    Flexible(
                      child: Text(
                        'ထည့်ရန်',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: DsfColors.primary,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
