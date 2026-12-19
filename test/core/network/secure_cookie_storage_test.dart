import 'package:cookie_jar/cookie_jar.dart';
import 'package:dhamma_school_foundation/core/network/secure_cookie_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('session cookies survive creation of a new persistent jar', () async {
    FlutterSecureStorage.setMockInitialValues({});
    const secureStorage = FlutterSecureStorage();
    const requestUri = 'https://api.example.test/api/user';
    final uri = Uri.parse(requestUri);

    final firstJar = PersistCookieJar(
      persistSession: true,
      storage: SecureCookieStorage(secureStorage),
    );
    await firstJar.saveFromResponse(uri, [
      Cookie('laravel_session', 'session-value'),
      Cookie('XSRF-TOKEN', 'csrf-value'),
    ]);

    final secondJar = PersistCookieJar(
      persistSession: true,
      storage: SecureCookieStorage(secureStorage),
    );
    final cookies = await secondJar.loadForRequest(uri);

    expect(
      cookies.map((cookie) => cookie.name),
      containsAll(['laravel_session', 'XSRF-TOKEN']),
    );
    expect(
      cookies.singleWhere((cookie) => cookie.name == 'laravel_session').value,
      'session-value',
    );
  });
}
