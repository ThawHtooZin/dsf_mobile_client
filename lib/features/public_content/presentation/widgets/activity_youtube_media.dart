import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../../../core/network/loading_deadline.dart';
import '../../../../core/theme/dsf_theme.dart';
import '../../domain/media/youtube_media.dart';

enum YouTubePlayerStartupStatus { loading, ready, failed }

class YouTubePlayerStartupGuard {
  YouTubePlayerStartupGuard({
    required this.onChanged,
    Duration timeout = loadingDeadline,
  }) {
    _timer = Timer(timeout, markFailed);
  }

  final VoidCallback onChanged;
  Timer? _timer;
  YouTubePlayerStartupStatus status = YouTubePlayerStartupStatus.loading;

  void markReady() {
    if (status != YouTubePlayerStartupStatus.loading) return;
    status = YouTubePlayerStartupStatus.ready;
    _timer?.cancel();
    onChanged();
  }

  void markFailed() {
    if (status == YouTubePlayerStartupStatus.failed) return;
    status = YouTubePlayerStartupStatus.failed;
    _timer?.cancel();
    onChanged();
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}

class ActivityYouTubeMedia extends StatefulWidget {
  const ActivityYouTubeMedia({required this.source, super.key});

  final Object? source;

  @override
  State<ActivityYouTubeMedia> createState() => _ActivityYouTubeMediaState();
}

class _ActivityYouTubeMediaState extends State<ActivityYouTubeMedia> {
  YoutubePlayerController? _controller;
  YouTubePlayerStartupGuard? _startup;
  Timer? _bufferTimer;
  String? _videoId;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  @override
  void didUpdateWidget(ActivityYouTubeMedia oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.source != widget.source) {
      _disposePlayer();
      _initializePlayer();
    }
  }

  @override
  void dispose() {
    _disposePlayer();
    super.dispose();
  }

  void _initializePlayer() {
    _videoId = YouTubeMedia.videoIdFrom(widget.source);
    if (_videoId == null) return;

    _startup = YouTubePlayerStartupGuard(
      onChanged: () {
        if (mounted) setState(() {});
      },
    );
    _controller = YoutubePlayerController(
      initialVideoId: _videoId!,
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
        enableCaption: true,
      ),
    )..addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    final controller = _controller;
    if (controller == null) return;
    if (controller.value.hasError) {
      _startup?.markFailed();
    } else if (controller.value.isReady) {
      _startup?.markReady();
      if (controller.value.playerState == PlayerState.buffering) {
        _bufferTimer ??= Timer(loadingDeadline, () => _startup?.markFailed());
      } else {
        _bufferTimer?.cancel();
        _bufferTimer = null;
      }
    }
  }

  void _disposePlayer() {
    _bufferTimer?.cancel();
    _bufferTimer = null;
    _startup?.dispose();
    _startup = null;
    _controller
      ?..removeListener(_onControllerChanged)
      ..dispose();
    _controller = null;
  }

  void _retry() {
    setState(() {
      _disposePlayer();
      _initializePlayer();
    });
  }

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    if (_videoId == null || _controller == null) {
      return _fallback('This video is unavailable.');
    }

    if (_startup?.status == YouTubePlayerStartupStatus.failed) {
      return _fallback(
        'This video could not be loaded. Please try again.',
        onRetry: _retry,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(DsfRadii.card),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : MediaQuery.sizeOf(context).width;
          return SizedBox(
            width: width,
            height: width * 9 / 16,
            child: YoutubePlayer(
              controller: _controller!,
              showVideoProgressIndicator: true,
              progressIndicatorColor: DsfColors.primary,
              progressColors: const ProgressBarColors(
                playedColor: DsfColors.primary,
                handleColor: DsfColors.primary,
              ),
              bufferIndicator: const Center(
                child: CircularProgressIndicator(color: DsfColors.primary),
              ),
              onReady: _startup?.markReady,
            ),
          );
        },
      ),
    );
  }

  Widget _fallback(String message, {VoidCallback? onRetry}) {
    return ColoredBox(
      color: DsfColors.background,
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.play_disabled_outlined, size: 38),
              const SizedBox(height: DsfSpacing.xs),
              Text(tr(message), textAlign: TextAlign.center),
              if (onRetry != null)
                TextButton.icon(
                  key: const ValueKey('youtube-retry'),
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: Text(tr("Retry")),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
