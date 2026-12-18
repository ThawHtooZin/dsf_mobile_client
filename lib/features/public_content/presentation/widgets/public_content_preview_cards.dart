import 'package:dsf_mobile_client/core/navigation/page_links.dart';
import 'package:dsf_mobile_client/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../domain/entities/public_content_models.dart';
import 'public_content_image.dart';

class AnnouncementPreviewCard extends StatelessWidget {
  const AnnouncementPreviewCard({required this.item, super.key});

  final Announcement item;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Card(
      key: ValueKey('home-announcement-${item.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => PageLinks.open(context, '/announcements/${item.id}'),
        child: Padding(
          padding: const EdgeInsets.all(DsfSpacing.sm),
          child: Row(
            children: [
              SizedBox(
                width: 92,
                height: 72,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(DsfRadii.card),
                  child: item.thumbnailUrl != null
                      ? PublicContentImage(
                          url: item.thumbnailUrl!,
                          fit: BoxFit.cover,
                        )
                      : const ColoredBox(
                          color: DsfColors.background,
                          child: Center(
                            child: Icon(
                              Icons.image_outlined,
                              color: DsfColors.mutedText,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: DsfSpacing.sm),
              Expanded(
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
                    if (item.publishAt != null || item.createdAt != null) ...[
                      const SizedBox(height: DsfSpacing.xs),
                      Text(
                        displayDate(
                          context,
                          (item.publishAt ?? item.createdAt)!,
                        ),
                        style: const TextStyle(
                          color: DsfColors.mutedText,
                          fontSize: DsfTypography.smallLabel,
                        ),
                      ),
                    ],
                    if (item.content.isNotEmpty) ...[
                      const SizedBox(height: DsfSpacing.xs),
                      Text(
                        item.content,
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
      ),
    );
  }
}

class ActivityPreviewCard extends StatelessWidget {
  const ActivityPreviewCard({required this.item, super.key});

  final Activity item;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Card(
      key: ValueKey('home-activity-${item.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => PageLinks.open(context, '/activities/${item.id}'),
        child: Padding(
          padding: const EdgeInsets.all(DsfSpacing.sm),
          child: Row(
            children: [
              SizedBox(
                width: 92,
                height: 72,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(DsfRadii.card),
                  child: item.thumbnailUrl != null
                      ? PublicContentImage(
                          url: item.thumbnailUrl!,
                          fit: BoxFit.cover,
                        )
                      : const ColoredBox(
                          color: DsfColors.background,
                          child: Center(
                            child: Icon(
                              Icons.image_outlined,
                              color: DsfColors.mutedText,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: DsfSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(
                          item.mediaType == 'video'
                              ? Icons.play_circle_outline
                              : Icons.image_outlined,
                          size: 16,
                          color: DsfColors.primary,
                        ),
                        const SizedBox(width: DsfSpacing.xs),
                        Expanded(
                          child: Text(
                            item.mediaType == 'video'
                                ? tr("Video")
                                : tr("Image"),
                            style: const TextStyle(
                              color: DsfColors.primary,
                              fontSize: DsfTypography.smallLabel,
                              fontWeight: FontWeight.w700,
                            ),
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
                        height: 1.25,
                      ),
                    ),
                    if (item.description.isNotEmpty) ...[
                      const SizedBox(height: DsfSpacing.xs),
                      Text(
                        item.description,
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
      ),
    );
  }
}
