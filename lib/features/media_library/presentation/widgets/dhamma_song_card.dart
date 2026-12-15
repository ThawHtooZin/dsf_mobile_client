import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../public_content/domain/media/youtube_media.dart';
import '../../domain/entities/media_models.dart';

class DhammaSongCard extends StatelessWidget {
  const DhammaSongCard({required this.song, required this.onOpen, super.key});

  final DhammaSong song;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final id = YouTubeMedia.videoIdFrom(song.youtubeUrl);
    if (id == null) return const SizedBox.shrink();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    'https://img.youtube.com/vi/$id/hqdefault.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const ColoredBox(color: DsfColors.background),
                  ),
                  const Center(
                    child: Icon(
                      Icons.play_circle_fill,
                      size: 52,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(DsfSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (song.description case final description?)
                    Text(description),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
