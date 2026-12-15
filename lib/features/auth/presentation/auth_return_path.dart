String? safeAuthReturnPath(String? value) {
  if (value == null ||
      !value.startsWith('/') ||
      value.startsWith('//') ||
      value.contains('\\')) {
    return null;
  }
  final uri = Uri.tryParse(value);
  if (uri == null ||
      uri.hasScheme ||
      uri.hasAuthority ||
      uri.path.startsWith('//') ||
      uri.path.contains('\\')) {
    return null;
  }
  return value;
}

String authRouteWithNext(String path, String? next) {
  final safe = safeAuthReturnPath(next);
  return Uri(
    path: path,
    queryParameters: safe == null ? null : {'next': safe},
  ).toString();
}
