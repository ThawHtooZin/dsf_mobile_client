import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/public_content_models.dart';
import '../../domain/entities/training_models.dart';
import '../../domain/failures/public_content_failure.dart';

class PublicContentRemoteDataSource {
  const PublicContentRemoteDataSource(this._dio);

  final Dio _dio;

  Future<PublicContentPage<Announcement>> getAnnouncements({
    required int page,
    required int perPage,
  }) => _run(() async {
    final response = await _dio.get<Object?>(
      '/api/announcements',
      queryParameters: {'page': page, 'per_page': perPage},
    );
    final payload = _map(response.data);
    final data = payload['data'];
    if (data is! List) {
      throw const FormatException('The announcement list is invalid.');
    }
    final meta = _map(payload['meta']);
    return PublicContentPage<Announcement>(
      items: data
          .map((item) => Announcement.fromJson(_map(item)))
          .toList(growable: false),
      currentPage: _int(meta['current_page']) ?? page,
      lastPage: _int(meta['last_page']) ?? page,
      perPage: _int(meta['per_page']) ?? perPage,
      total: _int(meta['total']) ?? data.length,
    );
  });

  Future<Announcement> getAnnouncement(int id) => _run(() async {
    final response = await _dio.get<Object?>('/api/announcements/$id');
    final payload = _map(response.data);
    return Announcement.fromJson(_map(payload['data']));
  });

  Future<PublicContentPage<Activity>> getActivities({
    required int page,
    required int perPage,
  }) => _run(() async {
    final response = await _dio.get<Object?>(
      '/api/activities',
      queryParameters: {'page': page, 'per_page': perPage},
    );
    final payload = _map(response.data);
    final data = payload['data'];
    if (data is! List) {
      throw const FormatException('The activity list is invalid.');
    }
    final meta = _map(payload['meta']);
    return PublicContentPage<Activity>(
      items: data
          .map((item) => Activity.fromJson(_map(item)))
          .toList(growable: false),
      currentPage: _int(meta['current_page']) ?? page,
      lastPage: _int(meta['last_page']) ?? page,
      perPage: _int(meta['per_page']) ?? perPage,
      total: _int(meta['total']) ?? data.length,
    );
  });

  Future<Activity> getActivity(int id) => _run(() async {
    final response = await _dio.get<Object?>('/api/activities/$id');
    final payload = _map(response.data);
    return Activity.fromJson(_map(payload['data']));
  });

  Future<PublicContentPage<VideoCourse>> getTrainingCourses({
    required TrainingCollectionContext context,
  }) => _run(() async {
    final response = await _dio.get<Object?>(
      '/api/tot/grades',
      queryParameters: {
        'collection': context.collection,
        'section': context.section,
        'page': context.page,
        'per_page': context.perPage,
      },
    );
    final payload = _map(response.data);
    final data = payload['data'];
    if (data is! List) {
      throw const FormatException('The training course list is invalid.');
    }
    final meta = _map(payload['meta']);
    return PublicContentPage<VideoCourse>(
      items: data
          .map((item) => VideoCourse.fromJson(_trainingMap(item)))
          .toList(growable: false),
      currentPage: _int(meta['current_page']) ?? context.page,
      lastPage: _int(meta['last_page']) ?? context.page,
      perPage: _int(meta['per_page']) ?? context.perPage,
      total: _int(meta['total']) ?? data.length,
    );
  });

  Future<VideoCourse> getTrainingCourse({
    required int id,
    required String collection,
  }) => _run(() async {
    final response = await _dio.get<Object?>(
      '/api/tot/grades/$id',
      queryParameters: {'collection': collection},
    );
    final payload = _map(response.data);
    return VideoCourse.fromJson(_map(payload['data']));
  });

  Future<PublicContentPage<VideoLesson>> getTrainingLessons({
    required int courseId,
    required String collection,
    int page = 1,
    int perPage = 50,
  }) => _run(() async {
    final response = await _dio.get<Object?>(
      '/api/tot/grades/$courseId/lessons',
      queryParameters: {
        'collection': collection,
        'page': page,
        'per_page': perPage,
      },
    );
    final payload = _map(response.data);
    final data = payload['data'];
    if (data is! List) {
      throw const FormatException('The training lesson list is invalid.');
    }
    final meta = _map(payload['meta']);
    return PublicContentPage<VideoLesson>(
      items: data
          .map((item) => VideoLesson.fromJson(_trainingMap(item)))
          .toList(growable: false),
      currentPage: _int(meta['current_page']) ?? page,
      lastPage: _int(meta['last_page']) ?? page,
      perPage: _int(meta['per_page']) ?? perPage,
      total: _int(meta['total']) ?? data.length,
    );
  });

  Future<VideoLesson> getTrainingLesson({
    required int id,
    required String collection,
  }) => _run(() async {
    final response = await _dio.get<Object?>(
      '/api/tot/lessons/$id',
      queryParameters: {'collection': collection},
    );
    final payload = _map(response.data);
    return VideoLesson.fromJson(_map(payload['data']));
  });

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        throw const PublicContentNotFoundFailure();
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.connectionError) {
        throw const PublicContentFailure(
          'Check your internet connection and try again.',
        );
      }
      throw const PublicContentFailure(
        'Content is unavailable right now. Please try again.',
      );
    } on FormatException catch (error) {
      if (kDebugMode) {
        debugPrint('Training API response parsing failed: ${error.message}');
      }
      throw const PublicContentFailure(
        'The server returned an invalid response. Please try again.',
      );
    }
  }

  Map<String, dynamic> _map(Object? value) {
    if (value is Map) return value.cast<String, dynamic>();
    if (kDebugMode) {
      debugPrint('Training API expected an object, got ${value.runtimeType}.');
    }
    throw const FormatException('Invalid response object.');
  }

  int? _int(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  Map<String, dynamic> _trainingMap(Object? value) {
    if (value is Map) return value.cast<String, dynamic>();
    throw const FormatException('Invalid training response object.');
  }
}
