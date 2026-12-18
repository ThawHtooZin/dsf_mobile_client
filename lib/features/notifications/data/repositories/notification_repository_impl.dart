import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/csrf_token_manager.dart';
import '../../domain/entities/notification_models.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_data_source.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl(this.remote);
  final NotificationRemoteDataSource remote;
  Future<T> run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (e) {
      if (kDebugMode) {
        debugPrint(
          '[API] ${e.requestOptions.method} '
          '${e.requestOptions.uri.path} failed '
          '(status: ${e.response?.statusCode ?? 'none'}, type: ${e.type.name})',
        );
      }
      throw NotificationFailure(e.response?.statusCode);
    } on CsrfTokenException catch (e) {
      if (kDebugMode) {
        debugPrint('[API] notification CSRF failed: ${e.message}');
      }
      throw const NotificationFailure(419);
    }
  }

  @override
  Future<NoticePage> list(int page) => run(() => remote.list(page));
  @override
  Future<DateTime> markRead(String id) => run(() => remote.markRead(id));
}
