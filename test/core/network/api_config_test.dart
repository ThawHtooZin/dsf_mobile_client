import 'package:dsf_mobile_client/core/network/api_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses the local Laravel origins by default in debug builds', () {
    final config = ApiConfig.fromEnvironment();

    expect(config.apiBaseUrl, 'http://127.0.0.1:8000');
    expect(config.authOrigin, 'http://localhost:5173');
  });

  test('normalizes valid backend and stateful frontend origins', () {
    final config = ApiConfig.fromValues(
      apiBaseUrl: 'https://api.example.test/',
      authOrigin: 'https://frontend.example.test/',
    );

    expect(config.apiBaseUrl, 'https://api.example.test');
    expect(config.authOrigin, 'https://frontend.example.test');
  });

  test('rejects missing origins', () {
    expect(
      () => ApiConfig.fromValues(apiBaseUrl: '', authOrigin: ''),
      throwsFormatException,
    );
  });

  test('rejects paths because both values must be origins', () {
    expect(
      () => ApiConfig.fromValues(
        apiBaseUrl: 'https://api.example.test/api',
        authOrigin: 'https://frontend.example.test',
      ),
      throwsFormatException,
    );
  });

  test('rejects non-http schemes', () {
    expect(
      () => ApiConfig.fromValues(
        apiBaseUrl: 'file:///tmp/api',
        authOrigin: 'https://frontend.example.test',
      ),
      throwsFormatException,
    );
  });
}
