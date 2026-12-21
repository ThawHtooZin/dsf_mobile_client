import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:dhamma_school_foundation/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:dhamma_school_foundation/features/auth/domain/failures/auth_failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late _FakeApi api;
  late AuthRemoteDataSource dataSource;

  setUp(() {
    api = _FakeApi();
    dataSource = AuthRemoteDataSource(dio: api.dio, cookieJar: api.cookieJar);
  });

  test('registration establishes CSRF and posts the backend fields', () async {
    api.responses['/api/register'] = _FakeResponse(201, {
      'message': 'Account registered.',
      'user': {'id': 7, 'name': 'Aung Aung', 'email': 'aung@example.com'},
    });

    final response = await dataSource.register(
      name: 'Aung Aung',
      email: 'aung@example.com',
      code: '123456',
      password: 'password123',
      passwordConfirmation: 'password123',
    );

    expect(_paths(api.requests), ['/sanctum/csrf-cookie', '/api/register']);
    final request = api.requests.last;
    expect(request.data, {
      'name': 'Aung Aung',
      'email': 'aung@example.com',
      'code': '123456',
      'password': 'password123',
      'password_confirmation': 'password123',
    });
    expect(request.headers['X-XSRF-TOKEN'], 'csrf=token+');
    expect(request.headers['cookie'], contains('dsf_session=session-value'));
    expect(request.headers['Origin'], _FakeApi.authOrigin);
    expect(response.user.id, 7);
    expect(response.user.name, 'Aung Aung');
    expect(response.user.email, 'aung@example.com');
  });

  test('registration code request sends email and locale', () async {
    api.responses['/api/register/code'] = _FakeResponse(202, {
      'message': 'If the request is accepted, a code will be sent.',
    });

    await dataSource.requestRegistrationCode(
      email: 'aung@example.com',
      locale: 'my',
    );

    expect(_paths(api.requests), [
      '/sanctum/csrf-cookie',
      '/api/register/code',
    ]);
    expect(api.requests.last.data, {
      'email': 'aung@example.com',
      'locale': 'my',
    });
    expect(api.requests.last.headers['X-XSRF-TOKEN'], 'csrf=token+');
  });

  test('login sends email and password and parses the session user', () async {
    api.responses['/api/login'] = _FakeResponse(200, {
      'message': 'Login successful.',
      'user': {'id': 9, 'name': 'Thiri', 'email': 'thiri@example.com'},
    });

    final response = await dataSource.login(
      email: 'thiri@example.com',
      password: 'password123',
    );

    expect(_paths(api.requests), ['/sanctum/csrf-cookie', '/api/login']);
    expect(api.requests.last.data, {
      'email': 'thiri@example.com',
      'password': 'password123',
    });
    expect(response.user.name, 'Thiri');
  });

  test('current user is fetched from the protected user endpoint', () async {
    api.responses['/api/user'] = _FakeResponse(200, {
      'user': {'id': 4, 'name': 'Mya', 'email': 'mya@example.com'},
    });

    final user = await dataSource.getCurrentUser();

    expect(_paths(api.requests), ['/api/user']);
    expect(user.id, 4);
    expect(user.name, 'Mya');
  });

  test('logout establishes CSRF before invalidating the session', () async {
    api.responses['/api/logout'] = _FakeResponse(200, {
      'message': 'Logout successful.',
    });

    await dataSource.logout();

    expect(_paths(api.requests), ['/sanctum/csrf-cookie', '/api/logout']);
    expect(api.requests.last.headers['X-XSRF-TOKEN'], 'csrf=token+');
    expect(api.requests.last.headers['cookie'], contains('dsf_session='));
  });

  test('login preserves the backend authentication error', () async {
    api.responses['/api/login'] = _FakeResponse(401, {
      'message': 'The provided credentials are incorrect.',
    });

    await expectLater(
      dataSource.login(email: 'bad@example.com', password: 'wrong-password'),
      throwsA(
        isA<AuthFailure>()
            .having((failure) => failure.statusCode, 'status', 401)
            .having(
              (failure) => failure.message,
              'message',
              'The provided credentials are incorrect.',
            ),
      ),
    );
  });

  test('registration preserves Laravel field validation errors', () async {
    api.responses['/api/register'] = _FakeResponse(422, {
      'message': 'The email has already been taken.',
      'errors': {
        'email': ['The email has already been taken.'],
      },
    });

    await expectLater(
      dataSource.register(
        name: 'Mya',
        email: 'mya@example.com',
        code: '123456',
        password: 'password123',
        passwordConfirmation: 'password123',
      ),
      throwsA(
        isA<AuthFailure>().having(
          (failure) => failure.fieldErrors['email'],
          'email errors',
          ['The email has already been taken.'],
        ),
      ),
    );
  });
}

List<String> _paths(List<RequestOptions> requests) {
  return requests.map((request) => request.uri.path).toList();
}

class _FakeApi {
  static const baseUrl = 'https://api.example.test';
  static const authOrigin = 'https://frontend.example.test';

  final cookieJar = CookieJar();
  final requests = <RequestOptions>[];
  final responses = <String, _FakeResponse>{};
  late final Dio dio =
      Dio(
          BaseOptions(
            baseUrl: baseUrl,
            headers: {'Accept': 'application/json', 'Origin': authOrigin},
          ),
        )
        ..interceptors.add(CookieManager(cookieJar))
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) async {
              requests.add(options);
              if (options.uri.path == '/sanctum/csrf-cookie') {
                await cookieJar.saveFromResponse(options.uri, [
                  Cookie.fromSetCookieValue(
                    'XSRF-TOKEN=csrf%3Dtoken%2B; Path=/; SameSite=Lax',
                  ),
                  Cookie.fromSetCookieValue(
                    'dsf_session=session-value; Path=/; HttpOnly; SameSite=Lax',
                  ),
                ]);
                handler.resolve(
                  Response<void>(
                    requestOptions: options,
                    statusCode: 204,
                    headers: Headers.fromMap({
                      'set-cookie': [
                        'XSRF-TOKEN=csrf%3Dtoken%2B; Path=/; SameSite=Lax',
                        'dsf_session=session-value; Path=/; HttpOnly; SameSite=Lax',
                      ],
                    }),
                  ),
                );
                return;
              }

              final fakeResponse = responses[options.uri.path];
              if (fakeResponse == null) {
                handler.reject(
                  DioException(
                    requestOptions: options,
                    message:
                        'No fake response registered for ${options.uri.path}',
                  ),
                );
                return;
              }

              final response = Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode: fakeResponse.statusCode,
                data: fakeResponse.data,
              );
              if (fakeResponse.statusCode >= 400) {
                handler.reject(
                  DioException(
                    requestOptions: options,
                    response: response,
                    type: DioExceptionType.badResponse,
                  ),
                );
              } else {
                handler.resolve(response);
              }
            },
          ),
        );
}

class _FakeResponse {
  const _FakeResponse(this.statusCode, this.data);

  final int statusCode;
  final Map<String, dynamic> data;
}
