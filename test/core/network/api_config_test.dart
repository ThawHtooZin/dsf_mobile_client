import 'package:dhamma_school_foundation/core/network/api_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses the Mac local hostname for debug iOS builds', () {
    final config = ApiConfig.fromEnvironment(
      targetPlatform: TargetPlatform.iOS,
      releaseMode: false,
    );

    expect(config.apiBaseUrl, 'http://thaws-mac-mini.local:8000');
    expect(config.authOrigin, 'http://localhost:5173');
  });

  test('uses the Android emulator host for debug Android builds', () {
    final config = ApiConfig.fromEnvironment(
      targetPlatform: TargetPlatform.android,
      releaseMode: false,
    );

    expect(config.apiBaseUrl, 'http://10.0.2.2:8000');
    expect(config.authOrigin, 'http://localhost:5173');
  });

  test('uses the production API and frontend for release builds', () {
    final config = ApiConfig.fromEnvironment(
      targetPlatform: TargetPlatform.iOS,
      releaseMode: true,
    );

    expect(config.apiBaseUrl, 'https://dsfapi.dhammaschoolfoundation.org');
    expect(config.authOrigin, 'https://dhammaschoolfoundation.org');
  });

  test('allows compile-time values to override build-mode defaults', () {
    final config = ApiConfig.fromEnvironment(
      targetPlatform: TargetPlatform.iOS,
      releaseMode: false,
      apiBaseUrlOverride: 'https://api.example.test/',
      authOriginOverride: 'https://frontend.example.test/',
    );

    expect(config.apiBaseUrl, 'https://api.example.test');
    expect(config.authOrigin, 'https://frontend.example.test');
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
