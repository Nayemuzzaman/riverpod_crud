/// A simple exception type for CRUD repository failures.
///
/// Throw this from a [CrudRepository] implementation when you want the notifier
/// to expose a clean, user-readable message through `CrudState.error`.
class CrudException implements Exception {
  /// A readable message describing the failure.
  final String message;

  /// The original error or context that caused this exception, if available.
  final Object? cause;

  /// Creates a CRUD exception with a readable [message].
  const CrudException(this.message, {this.cause});

  /// Returns the readable error message.
  @override
  String toString() => message;
}
