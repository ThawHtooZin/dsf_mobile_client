import 'package:dio/dio.dart';

import '../../../public_content/domain/media/public_image_url.dart';
import '../../domain/entities/media_models.dart';

class MediaRemoteDataSource {
  const MediaRemoteDataSource(this._dio, this._apiOrigin);

  final Dio _dio;
  final String _apiOrigin;

  Future<MediaPage<Publication>> publications(int page) =>
      _collection('/api/media/magazines-journals', page, (item) {
        return Publication(
          id: _positiveId(item['id']),
          title: _requiredText(item['title']),
          summary: _text(item['summary']),
          publicationDate: _text(item['publication_date']),
          sortOrder: _integer(item['sort_order']),
          isJournal: item['is_journal'] == true || item['is_journal'] == 1,
          coverUrl: _mediaUrl(item['cover_url']),
          previewUrl: _mediaUrl(item['preview_url']),
          downloadUrl: _mediaUrl(item['download_url']),
        );
      });

  Future<MediaPage<MediaGrade>> grades(int page) =>
      _collection('/api/media/grades', page, (item) {
        return MediaGrade(
          id: _positiveId(item['id']),
          name: _requiredText(item['name']),
          sortOrder: _integer(item['sort_order']),
          songCount: _nonnegative(item['song_count']),
        );
      });

  Future<MediaPage<GradeSong>> gradeSongs(int gradeId, int page) =>
      _collection('/api/media/grades/$gradeId/songs', page, (item) {
        return GradeSong(
          id: _positiveId(item['id']),
          title: _requiredText(item['title']),
          description: _text(item['description']),
          audioUrl: _mediaUrl(item['audio_url']),
        );
      });

  Future<MediaPage<DhammaSong>> dhammaSongs(int page) =>
      _collection('/api/media/dhamma-songs', page, (item) {
        return DhammaSong(
          id: _positiveId(item['id']),
          title: _requiredText(item['title']),
          description: _text(item['description']),
          youtubeUrl: _text(item['youtube_url']),
        );
      });

  Future<MediaPage<T>> _collection<T>(
    String path,
    int page,
    T Function(Map<String, dynamic>) parse,
  ) async {
    final response = await _dio.get<Object?>(
      path,
      queryParameters: {'page': page},
    );
    final payload = _map(response.data);
    final data = payload['data'];
    final meta = _map(payload['meta']);
    if (data is! List) throw const FormatException('Invalid media collection.');
    final currentPage = _positiveId(meta['current_page']);
    final lastPage = _positiveId(meta['last_page']);
    if (currentPage != page || lastPage < currentPage) {
      throw const FormatException('Invalid media pagination.');
    }
    return MediaPage(
      items: data.map((value) => parse(_map(value))).toList(growable: false),
      currentPage: currentPage,
      lastPage: lastPage,
      perPage: _positiveId(meta['per_page']),
      total: _nonnegative(meta['total']),
    );
  }

  String? _mediaUrl(Object? value) {
    final text = _text(value);
    if (text == null) return null;
    final uri = Uri.tryParse(text);
    if (uri == null ||
        !uri.hasAuthority ||
        !{'http', 'https'}.contains(uri.scheme) ||
        uri.userInfo.isNotEmpty) {
      return null;
    }
    return PublicImageUrl.resolve(text, apiBaseUrl: _apiOrigin);
  }

  Map<String, dynamic> _map(Object? value) {
    if (value is Map<String, dynamic>) return value;
    throw const FormatException('Invalid media response.');
  }

  String? _text(Object? value) {
    if (value is! String || value.trim().isEmpty) return null;
    return value.trim();
  }

  String _requiredText(Object? value) =>
      _text(value) ?? (throw const FormatException('Missing media title.'));

  int _integer(Object? value) {
    final number = value is int ? value : int.tryParse(value.toString());
    return number ?? (throw const FormatException('Invalid media number.'));
  }

  int _positiveId(Object? value) {
    final number = _integer(value);
    if (number < 1) throw const FormatException('Invalid media identifier.');
    return number;
  }

  int _nonnegative(Object? value) {
    final number = _integer(value);
    if (number < 0) throw const FormatException('Invalid media count.');
    return number;
  }
}
