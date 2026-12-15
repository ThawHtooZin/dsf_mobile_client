import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../domain/entities/media_models.dart';

class GradeSongTile extends StatelessWidget {
  const GradeSongTile({
    required this.song,
    required this.playing,
    required this.loading,
    required this.failed,
    required this.onToggle,
    super.key,
  });

  final GradeSong song;
  final bool playing;
  final bool loading;
  final bool failed;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(song.title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (song.description case final description?) Text(description),
          if (failed || song.audioUrl == null)
            const Text('Audio unavailable. Please try again.'),
        ],
      ),
      trailing: loading
          ? const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : IconButton(
              tooltip: (playing ? 'Pause ' : 'Play ') + song.title,
              onPressed: onToggle,
              color: DsfColors.primary,
              icon: Icon(playing ? Icons.pause_circle : Icons.play_circle),
              iconSize: 32,
            ),
    );
  }
}
