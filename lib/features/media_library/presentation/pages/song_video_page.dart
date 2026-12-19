import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../public_content/presentation/widgets/activity_youtube_media.dart';
import '../../../public_content/presentation/widgets/public_content_state_widgets.dart';
import '../../domain/entities/media_models.dart';

class SongVideoPage extends StatelessWidget {
  const SongVideoPage({required this.song, super.key});

  final DhammaSong? song;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final item = song;
    return PublicContentScaffold(
      title: item?.title ?? tr("Dhamma School Songs"),
      body: item == null
          ? Center(child: Text(tr("This video is unavailable.")))
          : ListView(
              padding: const EdgeInsets.all(DsfSpacing.md),
              children: [
                ActivityYouTubeMedia(source: item.youtubeUrl),
                const SizedBox(height: DsfSpacing.md),
                Text(item.title, style: Theme.of(context).textTheme.titleLarge),
                if (item.description case final description?)
                  Padding(
                    padding: const EdgeInsets.only(top: DsfSpacing.sm),
                    child: Text(description),
                  ),
              ],
            ),
    );
  }
}
