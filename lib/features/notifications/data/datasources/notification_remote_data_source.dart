import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';

import '../../../../core/network/csrf_token_manager.dart';
import '../../domain/entities/notification_models.dart';

class NotificationRemoteDataSource {
  const NotificationRemoteDataSource(this.dio, this.jar);
  final Dio dio;
  final CookieJar jar;
  Future<NoticePage> list(int page) async {
    final response = await dio.get<Map<String, dynamic>>(
      '/api/notifications',
      queryParameters: {'page': page},
    );
    final body = response.data!;
    final meta = body['meta'] as Map;
    return NoticePage(
      (body['data'] as List)
          .map(
            (e) => DonationNotice.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList(),
      meta['current_page'] as int,
      meta['last_page'] as int,
    );
  }

  Future<DateTime> markRead(String id) async {
    final token = await CsrfTokenManager(
      dio: dio,
      cookieJar: jar,
    ).prepareStateChangingRequest();
    final response = await dio.patch<Map<String, dynamic>>(
      '/api/notifications/${Uri.encodeComponent(id)}',
      options: Options(headers: {'X-XSRF-TOKEN': token}),
    );
    final data = response.data!['data'] as Map;
    return DateTime.parse(data['read_at'] as String);
  }
}
