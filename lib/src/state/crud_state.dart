/// A generic state object used by [CrudNotifier].
///
/// It stores the current list of items, loading flags, pagination information,
/// and the latest readable error message, if any. UI code can watch this state
/// to decide whether to show loading indicators, lists, pagination controls, or
/// error messages.
class CrudState<T> {
  /// The current items loaded by the notifier.
  final List<T> items;

  /// Whether the first page is currently being loaded.
  final bool isLoading;

  /// Whether the first page is being reloaded after data already exists.
  final bool isRefreshing;

  /// Whether the next page is currently being loaded.
  final bool isLoadingMore;

  /// The latest readable error message, or `null` when there is no error.
  final String? error;

  /// The most recently loaded page.
  final int page;

  /// Whether another page can be requested with `loadMore`.
  final bool hasMore;

  /// Creates an immutable CRUD state.
  ///
  /// The default state starts on page 1 with no items, no loading flags, no
  /// error, and `hasMore` set to `true`.
  const CrudState({
    this.items = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.error,
    this.page = 1,
    this.hasMore = true,
  });

  /// Returns a new [CrudState] with selected fields replaced.
  ///
  /// Pass `error: null` to clear the current error. Omit `error` to preserve
  /// the previous error value.
  CrudState<T> copyWith({
    List<T>? items,
    bool? isLoading,
    bool? isRefreshing,
    bool? isLoadingMore,
    Object? error = _unchanged,
    int? page,
    bool? hasMore,
  }) {
    return CrudState<T>(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: identical(error, _unchanged) ? this.error : error as String?,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

const Object _unchanged = Object();
