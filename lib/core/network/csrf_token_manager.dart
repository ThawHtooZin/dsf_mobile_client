import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';

class CsrfTokenManager {
  const CsrfTokenManager({required Dio dio, required CookieJar cookieJar})
    : _dio = dio,
      _cookieJar = cookieJar;

  final Dio _dio;
  final CookieJar _cookieJar;

  Future<String> prepareStateChangingRequest() async {
    await _dio.get<void>(
      '/sanctum/csrf-cookie',
      options: Options(headers: {'Accept': 'application/json'}),
    );

    final cookies = await _cookieJar.loadForRequest(
      Uri.parse(_dio.options.baseUrl),
    );
    for (final cookie in cookies) {
      if (cookie.name == 'XSRF-TOKEN') {
        try {
          return Uri.decodeComponent(cookie.value);
        } on FormatException {
          throw const CsrfTokenException(
            'The secure session returned an invalid CSRF token.',
          );
        }
      }
    }

    throw const CsrfTokenException(
      'The secure session could not be initialized. Please try again.',
    );
  }
}

class CsrfTokenException implements Exception {
  const CsrfTokenException(this.message);

  final String message;
}
