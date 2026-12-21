import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';

import '../../../../core/network/csrf_token_manager.dart';
import '../../domain/failures/auth_failure.dart';
import '../models/auth_response_model.dart';
import '../models/auth_user_model.dart';

class AuthRemoteDataSource {
  const AuthRemoteDataSource({required Dio dio, required CookieJar cookieJar})
    : _dio = dio,
      _cookieJar = cookieJar;

  final Dio _dio;
  final CookieJar _cookieJar;

  Future<void> requestRegistrationCode({
    required String email,
    required String locale,
  }) => _postJson('/api/register/code', {'email': email, 'locale': locale});

  Future<void> requestPasswordReset({
    required String email,
    required String locale,
  }) => _postJson('/api/password/forgot', {'email': email, 'locale': locale});

  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
    required String confirmation,
  }) => _postJson('/api/password/reset', {
    'email': email,
    'code': code,
    'password': password,
    'password_confirmation': confirmation,
  });

  Future<void> _postJson(String path, Map<String, String> data) async {
    final xsrfToken = await _prepareStateChangingRequest();
    try {
      await _dio.post<Object?>(
        path,
        data: data,
        options: _jsonOptions(xsrfToken),
      );
    } on DioException catch (error) {
      throw _toFailure(error);
    }
  }

  Future<AuthResponseModel> register({
    required String name,
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) async {
    final xsrfToken = await _prepareStateChangingRequest();
    try {
      final response = await _dio.post<Object?>(
        '/api/register',
        data: {
          'name': name,
          'email': email,
          'code': code,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
        options: _jsonOptions(xsrfToken),
      );
      return AuthResponseModel.fromJson(_jsonMap(response.data));
    } on DioException catch (error) {
      throw _toFailure(error);
    } on FormatException {
      throw const AuthFailure(
        message: 'The server returned an invalid registration response.',
      );
    }
  }

  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    final xsrfToken = await _prepareStateChangingRequest();
    try {
      final response = await _dio.post<Object?>(
        '/api/login',
        data: {'email': email, 'password': password},
        options: _jsonOptions(xsrfToken),
      );
      return AuthResponseModel.fromJson(_jsonMap(response.data));
    } on DioException catch (error) {
      throw _toFailure(error);
    } on FormatException {
      throw const AuthFailure(
        message: 'The server returned an invalid login response.',
      );
    }
  }

  Future<AuthResponseModel> googleLogin({
    required String idToken,
    String? password,
  }) async {
    final xsrfToken = await _prepareStateChangingRequest();
    try {
      final response = await _dio.post<Object?>(
        '/api/login/google',
        data: {'id_token': idToken, if (password != null) 'password': password},
        options: _jsonOptions(xsrfToken),
      );
      return AuthResponseModel.fromJson(_jsonMap(response.data));
    } on DioException catch (error) {
      throw _toFailure(error);
    } on FormatException {
      throw const AuthFailure(
        message: 'The server returned an invalid login response.',
      );
    }
  }

  Future<AuthUserModel> getCurrentUser() async {
    try {
      final response = await _dio.get<Object?>(
        '/api/user',
        options: Options(headers: {'Accept': 'application/json'}),
      );
      final user = _jsonMap(response.data)['user'];
      if (user is! Map) {
        throw const FormatException('The API user response is invalid.');
      }
      return AuthUserModel.fromJson(Map<String, dynamic>.from(user));
    } on DioException catch (error) {
      throw _toFailure(error);
    } on FormatException {
      throw const AuthFailure(
        message: 'The server returned an invalid current-user response.',
      );
    }
  }

  Future<void> logout() async {
    final xsrfToken = await _prepareStateChangingRequest();
    try {
      await _dio.post<Object?>('/api/logout', options: _jsonOptions(xsrfToken));
    } on DioException catch (error) {
      throw _toFailure(error);
    }
  }

  Future<String> _prepareStateChangingRequest() async {
    try {
      return await CsrfTokenManager(
        dio: _dio,
        cookieJar: _cookieJar,
      ).prepareStateChangingRequest();
    } on DioException catch (error) {
      throw _toFailure(error);
    } on CsrfTokenException catch (error) {
      throw AuthFailure(message: error.message);
    }
  }

  Options _jsonOptions(String xsrfToken) {
    return Options(
      contentType: Headers.jsonContentType,
      headers: {'Accept': 'application/json', 'X-XSRF-TOKEN': xsrfToken},
    );
  }

  Map<String, dynamic> _jsonMap(Object? value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    throw const FormatException('The server response is not a JSON object.');
  }

  AuthFailure _toFailure(DioException error) {
    final responseData = error.response?.data;
    final data = responseData is Map
        ? Map<String, dynamic>.from(responseData)
        : const <String, dynamic>{};
    final statusCode = error.response?.statusCode;
    final message = data['message'];

    return AuthFailure(
      statusCode: statusCode,
      code: data['code'] is String ? data['code'] as String : null,
      message: message is String && message.isNotEmpty
          ? message
          : statusCode == null
          ? 'Unable to reach the authentication service. Check your connection and try again.'
          : 'Something went wrong. Please try again.',
      fieldErrors: _fieldErrors(data['errors']),
    );
  }

  Map<String, List<String>> _fieldErrors(Object? value) {
    if (value is! Map) {
      return const {};
    }

    final errors = <String, List<String>>{};
    for (final entry in value.entries) {
      final messages = switch (entry.value) {
        String message => [message],
        List values => values.whereType<String>().toList(),
        _ => const <String>[],
      };
      if (messages.isNotEmpty) {
        errors['${entry.key}'] = messages;
      }
    }
    return errors;
  }
}
