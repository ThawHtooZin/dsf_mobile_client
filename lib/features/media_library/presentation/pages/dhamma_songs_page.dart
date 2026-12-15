import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../public_content/domain/media/youtube_media.dart';
import '../../../public_content/presentation/widgets/public_content_state_widgets.dart';
import '../../domain/entities/media_models.dart';
import '../providers/media_providers.dart';
import '../widgets/dhamma_song_card.dart';
import '../widgets/media_collection_view.dart';

class DhammaSongsPage extends ConsumerWidget {
  const DhammaSongsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(mediaRepositoryProvider);
    return PublicContentScaffold(
      title: 'Dhamma School Songs',
      body: MediaCollectionView<DhammaSong>(
        loadPage: repository.dhammaSongs,
        emptyMessage: 'No Dhamma School songs yet.',
        buildItems: (context, songs) {
          final valid = songs
              .where(
                (song) => YouTubeMedia.videoIdFrom(song.youtubeUrl) != null,
              )
              .toList();
          return [
            if (valid.isEmpty)
              const Padding(
                padding: EdgeInsets.all(DsfSpacing.xl),
                child: Center(child: Text('No playable videos found.')),
              ),
            for (final song in valid)
              Padding(
                padding: const EdgeInsets.only(bottom: DsfSpacing.md),
                child: DhammaSongCard(
                  song: song,
                  onOpen: () =>
                      context.push('/media/dhamma-songs/video', extra: song),
                ),
              ),
          ];
        },
      ),
    );
  }
}
