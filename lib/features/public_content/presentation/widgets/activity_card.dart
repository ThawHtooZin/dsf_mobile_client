import 'package:dsf_mobile_client/core/navigation/page_links.dart';
import 'package:dsf_mobile_client/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../domain/entities/public_content_models.dart';
import 'public_content_media_gallery.dart';

class ActivityCard extends StatelessWidget {
  const ActivityCard({required this.item, super.key});

  final Activity item;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final isVideo = item.mediaType == 'video';
    return Card(
      key: ValueKey('activity-card-${item.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => PageLinks.open(context, '/activities/${item.id}'),
        child: Padding(
          padding: const EdgeInsets.all(DsfSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.media.isNotEmpty)
                SizedBox(
                  width: 96,
                  child: PublicContentMediaGallery(
                    items: item.media,
                    title: item.title,
                  ),
                ),
              if (item.media.isNotEmpty) const SizedBox(width: DsfSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isVideo
                              ? Icons.play_circle_outline
                              : Icons.image_outlined,
                          size: 16,
                          color: DsfColors.primary,
                        ),
                        const SizedBox(width: DsfSpacing.xs),
                        Text(
                          isVideo ? tr("Video") : tr("Image"),
                          style: const TextStyle(
                            color: DsfColors.primary,
                            fontSize: DsfTypography.smallLabel,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: DsfSpacing.xs),
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: DsfColors.text,
                        fontSize: DsfTypography.label,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (item.description.isNotEmpty) ...[
                      const SizedBox(height: DsfSpacing.xs),
                      Text(
                        item.description,
                        maxLines: 3,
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
      ),
    );
  }
}
