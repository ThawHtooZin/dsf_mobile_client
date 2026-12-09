class PublicImageUrl {
  const PublicImageUrl._();

  static String resolve(String url, {required String apiBaseUrl}) {
    final imageUri = Uri.tryParse(url);
    final apiUri = Uri.tryParse(apiBaseUrl);
    if (imageUri == null ||
        apiUri == null ||
        !imageUri.hasAuthority ||
        !{'http', 'https'}.contains(imageUri.scheme) ||
        !{'http', 'https'}.contains(apiUri.scheme) ||
        apiUri.host.isEmpty ||
        !_isLoopbackHost(imageUri.host) ||
        _isLoopbackHost(apiUri.host)) {
      return url;
    }

    return Uri(
      scheme: apiUri.scheme,
      host: apiUri.host,
      port: apiUri.hasPort ? apiUri.port : null,
      path: imageUri.path,
      query: imageUri.hasQuery ? imageUri.query : null,
      fragment: imageUri.hasFragment ? imageUri.fragment : null,
    ).toString();
  }

  static bool _isLoopbackHost(String host) {
    return const {'localhost', '127.0.0.1', '::1'}.contains(host.toLowerCase());
  }
}
