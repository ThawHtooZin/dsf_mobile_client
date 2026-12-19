import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/loading_deadline.dart';
import '../../../public_content/domain/entities/public_content_models.dart';
import '../../../public_content/domain/repositories/public_content_repository.dart';
import '../../../public_content/public_content_dependencies.dart';
import '../../data/home_content_cache.dart';

final homeContentCacheProvider = Provider<HomeContentCache>((ref) {
  return HomeContentCache(origin: ref.watch(apiConfigProvider).apiBaseUrl);
});

final homeAnnouncementsProvider =
    AsyncNotifierProvider<HomeAnnouncementsController, List<Announcement>>(
      HomeAnnouncementsController.new,
      retry: noLoadingRetry,
    );

final homeActivitiesProvider =
    AsyncNotifierProvider<HomeActivitiesController, List<Activity>>(
      HomeActivitiesController.new,
      retry: noLoadingRetry,
    );

/// Home keeps its last nonempty preview while refreshing in the background.
abstract class HomePreviewController<T> extends AsyncNotifier<List<T>> {
  String get section;
  T decode(Map<String, dynamic> json);
  Map<String, dynamic> encode(T item);
  Future<List<T>> fetch(PublicContentRepository repository);

  late HomeContentCache _cache;
  late PublicContentRepository _repository;
  Future<List<T>>? _inFlight;

  @override
  Future<List<T>> build() async {
    _cache = ref.watch(homeContentCacheProvider);
    _repository = ref.watch(publicContentRepositoryProvider);
    final cached = await _cache.read(section, decode);
    if (!ref.mounted) return cached;
    if (cached.isNotEmpty) {
      // Publish the saved content before starting the network request.
      unawaited(
        Future<void>.delayed(Duration.zero, () {
          if (ref.mounted) unawaited(refresh());
        }),
      );
      return cached;
    }
    return _request();
  }

  Future<List<T>> _request() {
    final pending = _inFlight;
    if (pending != null) return pending;
    late final Future<List<T>> request;
    request = _load().whenComplete(() {
      if (identical(_inFlight, request)) _inFlight = null;
    });
    _inFlight = request;
    return request;
  }

  Future<List<T>> _load() async {
    final items = (await withLoadingDeadlineFor(
      ref,
      () => fetch(_repository),
    )).take(3).toList(growable: false);
    if (items.isNotEmpty) await _cache.write(section, items, encode);
    return items;
  }

  Future<void> refresh() async {
    try {
      final items = await _request();
      if (!ref.mounted) return;
      final previous = state.asData?.value;
      if (items.isNotEmpty || previous == null || previous.isEmpty) {
        state = AsyncData(items);
      }
    } catch (error, stackTrace) {
      if (!ref.mounted) return;
      final previous = state.asData?.value;
      if (previous == null || previous.isEmpty) {
        state = AsyncError(error, stackTrace);
      }
    }
  }
}

class HomeAnnouncementsController extends HomePreviewController<Announcement> {
  @override
  String get section => 'announcements';

  @override
  Announcement decode(Map<String, dynamic> json) => Announcement.fromJson(json);

  @override
  Map<String, dynamic> encode(Announcement item) => {
    'id': item.id,
    'title': item.title,
    'content': item.content,
    'status': item.status,
    'thumbnail_url': item.thumbnailUrl,
    'publish_at': item.publishAt,
    'created_at': item.createdAt,
  };

  @override
  Future<List<Announcement>> fetch(PublicContentRepository repository) async =>
      (await repository.getAnnouncements(page: 1, perPage: 50)).items;
}

class HomeActivitiesController extends HomePreviewController<Activity> {
  @override
  String get section => 'activities';

  @override
  Activity decode(Map<String, dynamic> json) => Activity.fromJson(json);

  @override
  Map<String, dynamic> encode(Activity item) => {
    'id': item.id,
    'title': item.title,
    'description': item.description,
    'media_type': item.mediaType,
    'thumbnail_url': item.thumbnailUrl,
    'video_url': item.videoUrl,
    'youtube_embed_url': item.youtubeEmbedUrl,
    'created_at': item.createdAt,
  };

  @override
  Future<List<Activity>> fetch(PublicContentRepository repository) async =>
      (await repository.getActivities(page: 1, perPage: 50)).items;
}
