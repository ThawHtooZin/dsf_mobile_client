import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../domain/entities/public_content_models.dart';
import 'public_content_media_gallery.dart';

class AnnouncementCard extends StatelessWidget {
  const AnnouncementCard({required this.item, super.key});

  final Announcement item;

  @override
  Widget build(BuildContext context) {
    final date = item.publishAt ?? item.createdAt;
    return Card(
      key: ValueKey('announcement-card-${item.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/announcements/${item.id}'),
        child: Padding(
          padding: const EdgeInsets.all(DsfSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.media.isNotEmpty)
                SizedBox(
                  width: 96,
                  child: PublicContentMediaGallery(items: item.media, title: item.title),
                ),
              if (item.media.isNotEmpty) const SizedBox(width: DsfSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: DsfColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (date != null) ...[
                      const SizedBox(height: DsfSpacing.xs),
                      Text(
                        date.split('T').first,
                        style: const TextStyle(
                          color: DsfColors.mutedText,
                          fontSize: 10,
                        ),
                      ),
                    ],
                    if (item.content.isNotEmpty) ...[
                      const SizedBox(height: DsfSpacing.xs),
                      Text(
                        item.content,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: DsfColors.mutedText,
                          fontSize: 11,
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
