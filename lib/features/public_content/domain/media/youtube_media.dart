class YouTubeMedia {
  const YouTubeMedia._();

  static String? videoIdFrom(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;

    final direct = RegExp(r'^[a-zA-Z0-9_-]{6,32}$').firstMatch(trimmed);
    if (direct != null) return direct.group(0);

    final uri = Uri.tryParse(trimmed);
    if (uri == null || !{'http', 'https'}.contains(uri.scheme)) return null;

    final host = uri.host.toLowerCase();
    if (host == 'youtu.be') {
      final id = uri.pathSegments.isEmpty ? null : uri.pathSegments.first;
      return _validId(id);
    }
    if (host == 'youtube.com' ||
        host == 'www.youtube.com' ||
        host == 'm.youtube.com') {
      if (uri.pathSegments.isNotEmpty &&
          uri.pathSegments.first == 'embed' &&
          uri.pathSegments.length >= 2) {
        return _validId(uri.pathSegments[1]);
      }
      return _validId(uri.queryParameters['v']);
    }
    return null;
  }

  static String? embedUrl(Object? value) {
    final id = videoIdFrom(value);
    return id == null ? null : 'https://www.youtube.com/embed/$id';
  }

  static String? _validId(String? value) {
    if (value == null || !RegExp(r'^[a-zA-Z0-9_-]{6,32}$').hasMatch(value)) {
      return null;
    }
    return value;
  }
}
