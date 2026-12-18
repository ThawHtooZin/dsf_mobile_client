import 'package:flutter/foundation.dart';

const _developmentAuthOrigin = 'http://localhost:5173';
const _productionApiBaseUrl = 'https://dsfapi.dhammaschoolfoundation.org';
const _productionAuthOrigin = 'https://dhammaschoolfoundation.org';

class ApiConfig {
  const ApiConfig._({required this.apiBaseUrl, required this.authOrigin});

  final String apiBaseUrl;
  final String authOrigin;

  factory ApiConfig.fromEnvironment({
    TargetPlatform? targetPlatform,
    bool? releaseMode,
    String apiBaseUrlOverride = const String.fromEnvironment('API_BASE_URL'),
    String authOriginOverride = const String.fromEnvironment('AUTH_ORIGIN'),
  }) {
    final isRelease = releaseMode ?? kReleaseMode;
    final platform = targetPlatform ?? defaultTargetPlatform;
    final defaultApiBaseUrl = isRelease
        ? _productionApiBaseUrl
        : _developmentApiBaseUrl(platform);
    final defaultAuthOrigin = isRelease
        ? _productionAuthOrigin
        : _developmentAuthOrigin;

    return ApiConfig.fromValues(
      apiBaseUrl: apiBaseUrlOverride.trim().isEmpty
          ? defaultApiBaseUrl
          : apiBaseUrlOverride,
      authOrigin: authOriginOverride.trim().isEmpty
          ? defaultAuthOrigin
          : authOriginOverride,
    );
  }

  factory ApiConfig.fromValues({
    required String apiBaseUrl,
    required String authOrigin,
  }) {
    return ApiConfig._(
      apiBaseUrl: _parseOrigin('API_BASE_URL', apiBaseUrl),
      authOrigin: _parseOrigin('AUTH_ORIGIN', authOrigin),
    );
  }

  static String _parseOrigin(String name, String value) {
    if (value.trim().isEmpty) {
      throw FormatException('$name must be configured as an HTTP(S) origin.');
    }

    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        !{'http', 'https'}.contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        (uri.path.isNotEmpty && uri.path != '/') ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw FormatException('$name must be configured as an HTTP(S) origin.');
    }

    return uri.origin;
  }

  static String _developmentApiBaseUrl(TargetPlatform platform) {
    return switch (platform) {
      TargetPlatform.iOS => 'http://thaws-mac-mini.local:8000',
      TargetPlatform.android => 'http://10.0.2.2:8000',
      _ => 'http://127.0.0.1:8000',
    };
  }
}
