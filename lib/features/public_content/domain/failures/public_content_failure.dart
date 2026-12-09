class PublicContentFailure implements Exception {
  const PublicContentFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class PublicContentNotFoundFailure extends PublicContentFailure {
  const PublicContentNotFoundFailure()
    : super('The requested content was not found.');
}
