import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../../shared/widgets/dsf_asset_image.dart';
import '../models/home_preview_content.dart';

class HomeContentCard extends StatelessWidget {
  const HomeContentCard({required this.item, super.key});

  final HomePreviewItem item;

  @override
  Widget build(BuildContext context) {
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
                      fontSize: DsfTypography.label,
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
                        fontSize: DsfTypography.smallLabel,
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
