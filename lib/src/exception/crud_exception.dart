class CrudException implements Exception {
  final String message;
  final Object? cause;

  const CrudException(this.message, {this.cause});

  @override
  String toString() => message;
}
