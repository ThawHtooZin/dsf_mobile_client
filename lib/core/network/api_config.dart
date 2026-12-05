const _localApiBaseUrl = 'http://127.0.0.1:8000';
const _localAuthOrigin = 'http://localhost:5173';
const _defaultApiBaseUrl = bool.fromEnvironment('dart.vm.product')
    ? ''
    : _localApiBaseUrl;
const _defaultAuthOrigin = bool.fromEnvironment('dart.vm.product')
    ? ''
    : _localAuthOrigin;

class ApiConfig {
  const ApiConfig._({required this.apiBaseUrl, required this.authOrigin});

  final String apiBaseUrl;
  final String authOrigin;

  factory ApiConfig.fromEnvironment() {
    return ApiConfig.fromValues(
      apiBaseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: _defaultApiBaseUrl,
      ),
      authOrigin: const String.fromEnvironment(
        'AUTH_ORIGIN',
        defaultValue: _defaultAuthOrigin,
      ),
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
}
