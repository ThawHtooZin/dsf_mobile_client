import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_config.dart';
import 'loading_deadline.dart';
import 'secure_cookie_storage.dart';

final apiConfigProvider = Provider<ApiConfig>(
  (ref) => ApiConfig.fromEnvironment(),
);

final sessionCookieJarProvider = Provider<CookieJar>(
  (ref) => PersistCookieJar(
    persistSession: true,
    storage: SecureCookieStorage(const FlutterSecureStorage()),
  ),
);

final apiClientProvider = Provider<Dio>((ref) {
  final config = ref.watch(apiConfigProvider);
  final headers = <String, Object>{'Accept': 'application/json'};
  if (!kIsWeb) {
    headers['Origin'] = config.authOrigin;
  }

  final dio =
      Dio(
          BaseOptions(
            baseUrl: config.apiBaseUrl,
            headers: headers,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
            sendTimeout: const Duration(seconds: 10),
          ),
        )
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              options.cancelToken ??= currentLoadingToken;
              handler.next(options);
            },
          ),
        )
        ..interceptors.add(CookieManager(ref.watch(sessionCookieJarProvider)));

  if (kDebugMode) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) {
          final status = error.response?.statusCode;
          debugPrint(
            '[API] ${error.requestOptions.method} '
            '${error.requestOptions.uri.path} failed '
            '(type: ${error.type.name}, status: ${status ?? 'none'}): '
            '${error.message ?? error.error.runtimeType}',
          );
          handler.next(error);
        },
      ),
    );
  }

  ref.onDispose(() => dio.close(force: true));
  return dio;
});
