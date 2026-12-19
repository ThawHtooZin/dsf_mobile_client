import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../../shared/widgets/media_gallery.dart';
import '../../domain/entities/public_content_models.dart';
import '../../domain/media/youtube_media.dart';
import 'activity_youtube_media.dart';
import 'public_content_image.dart';

class PublicContentMediaGallery extends StatelessWidget {
  const PublicContentMediaGallery({
    required this.items,
    required this.title,
    super.key,
  });
  final List<ContentMediaItem> items;
  final String title;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    if (items.isEmpty) return const SizedBox.shrink();
    if (items.length == 1 &&
        items.first.kind == 'video' &&
        YouTubeMedia.videoIdFrom(items.first.url) != null) {
      return ActivityYouTubeMedia(source: items.first.url);
    }
    return MediaGallery(
      title: title,
      itemCount: items.length,
      thumbnailBuilder: (context, index) {
        final item = items[index];
        return Stack(
          fit: StackFit.expand,
          children: [
            _tile(item),
            if (item.kind == 'video')
              const Center(
                child: Icon(
                  Icons.play_circle_fill,
                  size: 48,
                  color: Colors.white,
                ),
              ),
          ],
        );
      },
      viewerBuilder: (context, index) => _viewerItem(items[index]),
    );
  }

  Widget _tile(ContentMediaItem item) {
    if (item.kind == 'image' && item.url != null) {
      return PublicContentImage(url: item.url!, fit: BoxFit.cover);
    }
    final videoId = item.kind == 'video'
        ? YouTubeMedia.videoIdFrom(item.url)
        : null;
    if (videoId != null) {
      return PublicContentImage(
        url: 'https://img.youtube.com/vi/$videoId/hqdefault.jpg',
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) =>
            const ColoredBox(color: DsfColors.background),
      );
    }
    return const ColoredBox(
      color: DsfColors.background,
      child: Center(
        child: Icon(Icons.perm_media_outlined, color: DsfColors.mutedText),
      ),
    );
  }
}

Widget _viewerItem(ContentMediaItem item) {
  if (item.kind == 'image' && item.url != null) {
    return Center(
      child: InteractiveViewer(
        child: PublicContentImage(url: item.url!, fit: BoxFit.contain),
      ),
    );
  }
  if (item.kind == 'video' && YouTubeMedia.videoIdFrom(item.url) != null) {
    return Center(
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ActivityYouTubeMedia(source: item.url),
      ),
    );
  }
  return Center(
    child: Text(tr("Media unavailable"), style: TextStyle(color: Colors.white)),
  );
}
