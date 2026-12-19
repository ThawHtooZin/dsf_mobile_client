class AuthFailure implements Exception {
  const AuthFailure({
    required this.message,
    this.statusCode,
    this.code,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;
  final String? code;
  final Map<String, List<String>> fieldErrors;

  @override
  String toString() => message;
}
