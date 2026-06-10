class PaginationConfig {
  final int initialPage;
  final int limit;

  const PaginationConfig({
    this.initialPage = 1,
    this.limit = 20,
  })  : assert(initialPage > 0, 'initialPage must be greater than 0'),
        assert(limit > 0, 'limit must be greater than 0');
}
