import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';

class CsrfTokenManager {
  const CsrfTokenManager({required Dio dio, required CookieJar cookieJar})
    : _dio = dio,
      _cookieJar = cookieJar;

  final Dio _dio;
  final CookieJar _cookieJar;

  Future<String> prepareStateChangingRequest() async {
    final response = await _dio.get<void>(
      '/sanctum/csrf-cookie',
      options: Options(headers: {'Accept': 'application/json'}),
    );

    // A production server may redirect to its canonical host. Cookies belong
    // to the final response origin, which can differ from Dio's configured URL.
    final responseUri = response.realUri;
    final setCookieHeaders = response.headers['set-cookie'] ?? const [];
    final responseCookies = <Cookie>[];
    for (final header in setCookieHeaders) {
      // Some proxies combine multiple Set-Cookie values into one header.
      for (final value in header.split(RegExp(r',(?=[^;,]+=)'))) {
        try {
          responseCookies.add(Cookie.fromSetCookieValue(value.trim()));
        } catch (_) {
          // Ignore malformed proxy headers and continue with valid cookies.
        }
      }
    }
    if (responseCookies.isNotEmpty) {
      await _cookieJar.saveFromResponse(responseUri, responseCookies);
    }

    final cookies = await _cookieJar.loadForRequest(responseUri);
    final xsrfCookie = _findXsrfCookie(cookies) ??
        _findXsrfCookie(responseCookies);
    if (xsrfCookie == null) {
      throw const CsrfTokenException(
        'The secure session could not be initialized. Please try again.',
      );
    }

    try {
      return Uri.decodeComponent(xsrfCookie.value);
    } on FormatException {
      throw const CsrfTokenException(
        'The secure session returned an invalid CSRF token.',
      );
    }
  }

  Cookie? _findXsrfCookie(Iterable<Cookie> cookies) {
    for (final cookie in cookies) {
      if (cookie.name == 'XSRF-TOKEN') return cookie;
    }
    return null;
  }
}

class CsrfTokenException implements Exception {
  const CsrfTokenException(this.message);

  final String message;
}
