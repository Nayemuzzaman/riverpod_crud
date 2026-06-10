/// Configuration for page-based pagination.
///
/// Use this when creating a [CrudNotifier] or `crudNotifierProvider` to control
/// which page is loaded first and how many items are requested per page.
class PaginationConfig {
  /// The first page that should be fetched.
  final int initialPage;

  /// The maximum number of items requested per page.
  final int limit;

  /// Creates a pagination configuration.
  ///
  /// Both [initialPage] and [limit] must be greater than zero.
  const PaginationConfig({
    this.initialPage = 1,
    this.limit = 20,
  })  : assert(initialPage > 0, 'initialPage must be greater than 0'),
        assert(limit > 0, 'limit must be greater than 0');
}
