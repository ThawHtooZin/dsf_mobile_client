import 'package:flutter/material.dart';

import '../../domain/media/youtube_media.dart';
import 'activity_youtube_media.dart';
import 'training_scaffold.dart';

class TrainingYouTubeMedia extends StatelessWidget {
  const TrainingYouTubeMedia({
    required this.mediaType,
    required this.source,
    super.key,
  });

  final String mediaType;
  final String? source;

  static String? validatedSource(String mediaType, String? source) {
    if (mediaType != 'youtube') return null;
    return YouTubeMedia.embedUrl(source);
  }

  @override
  Widget build(BuildContext context) {
    final validated = validatedSource(mediaType, source);
    if (validated == null) {
      return trainingUnavailableMedia();
    }
    return ActivityYouTubeMedia(source: validated);
  }
}
