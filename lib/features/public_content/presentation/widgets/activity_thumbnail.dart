import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../domain/entities/public_content_models.dart';
import 'public_content_image.dart';

/// A still image for activity lists. Video playback is available on the detail page.
class ActivityThumbnail extends StatelessWidget {
  const ActivityThumbnail({
    required this.item,
    this.cacheImage = false,
    super.key,
  });

  final Activity item;
  final bool cacheImage;

  @override
  Widget build(BuildContext context) {
    final url = item.thumbnailUrl;
    final placeholder = ColoredBox(
      color: DsfColors.background,
      child: Center(
        child: Icon(
          item.mediaType == 'video'
              ? Icons.videocam_outlined
              : Icons.image_outlined,
          size: 22,
          color: DsfColors.mutedText,
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(DsfRadii.card),
      child: url == null
          ? placeholder
          : PublicContentImage(
              url: url,
              cacheImage: cacheImage,
              placeholder: placeholder,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}
