import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../../core/network/loading_deadline.dart';
import '../../../../core/theme/dsf_theme.dart';
import '../../../public_content/presentation/widgets/public_content_state_widgets.dart';
import '../../domain/entities/media_models.dart';
import '../providers/media_providers.dart';
import '../widgets/grade_song_tile.dart';
import '../widgets/media_collection_view.dart';

class GradeSongsPage extends ConsumerStatefulWidget {
  const GradeSongsPage({super.key});

  @override
  ConsumerState<GradeSongsPage> createState() => _GradeSongsPageState();
}

class _GradeSongsPageState extends ConsumerState<GradeSongsPage>
    with WidgetsBindingObserver {
  final _player = AudioPlayer();
  StreamSubscription<PlayerState>? _stateSubscription;
  StreamSubscription<PlayerException>? _errorSubscription;
  int? _expandedGrade;
  int? _selectedSong;
  int _generation = 0;
  bool _loading = false;
  bool _failed = false;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _stateSubscription = _player.playerStateStream.listen((state) {
      if (!mounted) return;
      setState(() {
        _playing =
            state.playing && state.processingState != ProcessingState.completed;
      });
    });
    _errorSubscription = _player.errorStream.listen((error) {
      if (!mounted || _selectedSong == null) return;
      setState(() {
        _failed = true;
        _loading = false;
        _playing = false;
      });
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _stop();
    }
  }

  void _stop() {
    _generation++;
    if (mounted) {
      setState(() {
        _selectedSong = null;
        _loading = false;
        _failed = false;
        _playing = false;
      });
    }
    unawaited(_player.stop().catchError((Object _) {}));
  }

  void _toggleGrade(int id) {
    _stop();
    setState(() => _expandedGrade = _expandedGrade == id ? null : id);
  }

  Future<void> _toggleSong(GradeSong song) async {
    final url = song.audioUrl;
    if (url == null || _loading) return;
    final generation = ++_generation;
    try {
      if (_selectedSong == song.id && !_failed) {
        if (_playing) {
          await _player.pause();
        } else {
          if (_player.processingState == ProcessingState.completed) {
            await _player.seek(Duration.zero);
          }
          if (generation == _generation) _play(generation);
        }
        return;
      }
      setState(() {
        _selectedSong = song.id;
        _loading = true;
        _failed = false;
        _playing = false;
      });
      await withLoadingDeadline(() async {
        await _player.stop();
        if (!mounted || generation != _generation) return;
        await _player.setUrl(url);
      });
      if (!mounted || generation != _generation) return;
      setState(() => _loading = false);
      _play(generation);
    } catch (_) {
      if (!mounted || generation != _generation) return;
      _generation++;
      unawaited(_player.stop().catchError((Object _) {}));
      setState(() {
        _loading = false;
        _failed = true;
        _playing = false;
      });
    }
  }

  void _play(int generation) {
    unawaited(
      _player.play().catchError((Object _) {
        if (!mounted || generation != _generation) return;
        setState(() {
          _failed = true;
          _playing = false;
        });
      }),
    );
  }

  @override
  void dispose() {
    _generation++;
    WidgetsBinding.instance.removeObserver(this);
    _stateSubscription?.cancel();
    _errorSubscription?.cancel();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final repository = ref.watch(mediaRepositoryProvider);
    return PublicContentScaffold(
      title: tr("Songs by Grade"),
      body: MediaCollectionView<MediaGrade>(
        loadPage: repository.grades,
        emptyMessage: tr("No grades yet."),
        buildItems: (context, grades) => [
          for (final band in ['Primary', 'Middle', 'High', 'Other'])
            if (grades.any((grade) => grade.band == band)) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: DsfSpacing.md),
                child: Text(
                  tr(band),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              for (final grade in grades.where((grade) => grade.band == band))
                Padding(
                  key: ValueKey(grade.id),
                  padding: const EdgeInsets.only(bottom: DsfSpacing.sm),
                  child: Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ListTile(
                          title: Text(grade.name),
                          subtitle: Text(
                            '${displayNumber(grade.songCount)} ${tr(grade.songCount == 1 ? 'song' : 'songs')}',
                          ),
                          trailing: Icon(
                            _expandedGrade == grade.id
                                ? Icons.expand_less
                                : Icons.expand_more,
                          ),
                          onTap: () => _toggleGrade(grade.id),
                        ),
                        if (_expandedGrade == grade.id)
                          MediaCollectionView<GradeSong>(
                            key: ValueKey(grade.id),
                            embedded: true,
                            loadPage: (page) =>
                                repository.gradeSongs(grade.id, page),
                            emptyMessage: tr("No songs yet."),
                            buildItems: (context, songs) => [
                              for (final song in songs)
                                GradeSongTile(
                                  key: ValueKey(song.id),
                                  song: song,
                                  playing: _selectedSong == song.id && _playing,
                                  loading: _selectedSong == song.id && _loading,
                                  failed: _selectedSong == song.id && _failed,
                                  onToggle: song.audioUrl == null
                                      ? null
                                      : () => _toggleSong(song),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
            ],
        ],
      ),
    );
  }
}
