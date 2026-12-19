import '../media/youtube_media.dart';

class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.status,
    this.imageUrl,
    this.media = const [],
    this.publishAt,
    this.createdAt,
  });

  final int id;
  final String title;
  final String content;
  final bool status;
  final String? imageUrl;
  final List<ContentMediaItem> media;
  String? get thumbnailUrl => imageUrl;
  final String? publishAt;
  final String? createdAt;

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: _int(json['id']),
      title: _string(json['title']),
      content: _string(json['content']),
      status: json['status'] == true,
      imageUrl: _nullableString(json['thumbnail_url']) ?? _nullableString(json['image_url']),
      media: _media(json['media'], fallbackImage: _nullableString(json['thumbnail_url']) ?? _nullableString(json['image_url'])),
      publishAt: _nullableString(json['publish_at']),
      createdAt: _nullableString(json['created_at']),
    );
  }
}

class Activity {
  const Activity({
    required this.id,
    required this.title,
    required this.description,
    required this.mediaType,
    this.imageUrl,
    this.media = const [],
    this.videoUrl,
    this.youtubeEmbedUrl,
    this.createdAt,
  });

  final int id;
  final String title;
  final String description;
  final String mediaType;
  final String? imageUrl;
  final List<ContentMediaItem> media;
  String? get thumbnailUrl {
    if (imageUrl != null) return imageUrl;
    for (final item in media) {
      if (item.kind == 'image' && item.url?.isNotEmpty == true) return item.url;
    }
    for (final source in [
      youtubeEmbedUrl,
      videoUrl,
      for (final item in media)
        if (item.kind == 'video') item.url,
    ]) {
      final id = YouTubeMedia.videoIdFrom(source);
      if (id != null) return 'https://img.youtube.com/vi/$id/hqdefault.jpg';
    }
    return null;
  }
  final String? videoUrl;
  final String? youtubeEmbedUrl;
  final String? createdAt;

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: _int(json['id']),
      title: _string(json['title']),
      description: _nullableString(json['description']) ?? '',
      mediaType: _nullableString(json['media_type']) ?? '',
      imageUrl: _nullableString(json['thumbnail_url']) ?? _nullableString(json['image_url']),
      media: _media(json['media'], fallbackImage: _nullableString(json['thumbnail_url']) ?? _nullableString(json['image_url']), fallbackVideo: _nullableString(json['youtube_embed_url']) ?? _nullableString(json['video_url'])),
      videoUrl: _nullableString(json['video_url']),
      youtubeEmbedUrl: _nullableString(json['youtube_embed_url']),
      createdAt: _nullableString(json['created_at']),
    );
  }
}

class ContentMediaItem {
  const ContentMediaItem({this.id, required this.kind, this.url, this.mimeType, this.sortOrder = 0});
  final int? id;
  final String kind;
  final String? url;
  final String? mimeType;
  final int sortOrder;

  factory ContentMediaItem.fromJson(Map<String, dynamic> json) => ContentMediaItem(
    id: json['id'] is int ? json['id'] as int : null,
    kind: _nullableString(json['kind']) ?? 'unknown',
    url: _nullableString(json['url']),
    mimeType: _nullableString(json['mime_type']),
    sortOrder: json['sort_order'] is num ? (json['sort_order'] as num).toInt() : 0,
  );
}

List<ContentMediaItem> _media(Object? value, {String? fallbackImage, String? fallbackVideo}) {
  if (value is List) {
    final items = value.whereType<Map>().map((item) => ContentMediaItem.fromJson(item.cast<String, dynamic>())).toList();
    items.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return List.unmodifiable(items);
  }
  if (fallbackImage != null) return [ContentMediaItem(kind: 'image', url: fallbackImage)];
  if (fallbackVideo != null) return [ContentMediaItem(kind: 'video', url: fallbackVideo)];
  return const [];
}

class PublicContentPage<T> {
  const PublicContentPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  final List<T> items;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
}

int _int(Object? value) {
  if (value is int) return value;
  if (value is String) return int.tryParse(value) ?? 0;
  if (value is num) return value.toInt();
  throw const FormatException('Invalid integer value.');
}

String _string(Object? value) {
  if (value is String) return value;
  throw const FormatException('Invalid string value.');
}

String? _nullableString(Object? value) =>
    value is String && value.isNotEmpty ? value : null;
