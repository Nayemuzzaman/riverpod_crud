import 'package:riverpod/riverpod.dart';

import '../exception/crud_exception.dart';
import '../pagination/pagination_config.dart';
import '../repository/crud_repository.dart';
import '../state/crud_state.dart';

/// Configuration used to create a [CrudNotifier].
///
/// Riverpod's [Notifier] is created by a provider, so this object groups the
/// repository, ID getter, pagination settings, and optimistic update behavior
/// required by the notifier.
class CrudNotifierConfig<T, ID> {
  /// Creates a CRUD notifier configuration.
  const CrudNotifierConfig({
    required this.repository,
    required this.getId,
    this.paginationConfig = const PaginationConfig(),
    this.optimisticUpdate = true,
  });

  /// The repository that performs data operations.
  final CrudRepository<T, ID> repository;

  /// Extracts the unique ID from an item.
  final ID Function(T item) getId;

  /// Controls page and limit values for fetch operations.
  final PaginationConfig paginationConfig;

  /// Whether create, update, and delete should update local state immediately.
  final bool optimisticUpdate;
}

/// A Riverpod [Notifier] that manages generic CRUD state.
///
/// Use this class when you want reusable fetch, refresh, pagination, create,
/// update, delete, error handling, and optional optimistic update behavior for
/// any model type. The notifier delegates actual persistence to a
/// [CrudRepository].
class CrudNotifier<T, ID> extends Notifier<CrudState<T>> {
  /// Creates a CRUD notifier.
  ///
  /// [config] contains the repository, ID getter, pagination settings, and
  /// optimistic update behavior.
  CrudNotifier(this.config);

  /// The configuration used by this notifier.
  final CrudNotifierConfig<T, ID> config;

  CrudRepository<T, ID> get _repository => config.repository;

  ID Function(T item) get _getId => config.getId;

  PaginationConfig get _paginationConfig => config.paginationConfig;

  bool get _optimisticUpdate => config.optimisticUpdate;

  /// Creates the initial state for this notifier.
  ///
  /// The initial page comes from [PaginationConfig.initialPage]. Call
  /// [fetchInitial] to load data from the repository.
  @override
  CrudState<T> build() {
    return CrudState<T>(page: _paginationConfig.initialPage);
  }

  /// Loads the first page and replaces the current items.
  ///
  /// This sets `isLoading` while the request is running. Errors are caught and
  /// stored in `state.error` instead of being thrown.
  Future<void> fetchInitial() async {
    final page = _paginationConfig.initialPage;

    state = state.copyWith(
      isLoading: true,
      isRefreshing: false,
      isLoadingMore: false,
      error: null,
      page: page,
      hasMore: true,
    );

    try {
      final items = await _repository.fetch(
        page: page,
        limit: _paginationConfig.limit,
      );

      state = state.copyWith(
        items: items,
        isLoading: false,
        page: page,
        hasMore: items.length >= _paginationConfig.limit,
        error: null,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: _readableError(error),
      );
    }
  }

  /// Reloads the first page and replaces the current items.
  ///
  /// This is intended for pull-to-refresh or manual refresh buttons. It sets
  /// `isRefreshing` while the request is running and resets pagination back to
  /// the configured initial page.
  Future<void> refresh() async {
    final page = _paginationConfig.initialPage;

    state = state.copyWith(
      isRefreshing: true,
      isLoadingMore: false,
      error: null,
      page: page,
      hasMore: true,
    );

    try {
      final items = await _repository.fetch(
        page: page,
        limit: _paginationConfig.limit,
      );

      state = state.copyWith(
        items: items,
        isRefreshing: false,
        page: page,
        hasMore: items.length >= _paginationConfig.limit,
        error: null,
      );
    } catch (error) {
      state = state.copyWith(
        isRefreshing: false,
        error: _readableError(error),
      );
    }
  }

  /// Loads the next page and appends it to the current items.
  ///
  /// The method does nothing when `state.hasMore` is `false`, or when an
  /// initial load or refresh is already running. It sets `hasMore` to `false`
  /// when the fetched page contains fewer items than the configured limit.
  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoading || state.isRefreshing) {
      return;
    }

    final nextPage = state.page + 1;

    state = state.copyWith(
      isLoadingMore: true,
      error: null,
    );

    try {
      final items = await _repository.fetch(
        page: nextPage,
        limit: _paginationConfig.limit,
      );

      state = state.copyWith(
        items: [...state.items, ...items],
        isLoadingMore: false,
        page: nextPage,
        hasMore: items.length >= _paginationConfig.limit,
        error: null,
      );
    } catch (error) {
      state = state.copyWith(
        isLoadingMore: false,
        error: _readableError(error),
      );
    }
  }

  /// Creates [item] and adds the created item to the top of the list.
  ///
  /// With optimistic updates enabled, [item] is added immediately and rolled
  /// back if the repository fails. Without optimistic updates, state changes
  /// only after the repository succeeds.
  Future<void> create(T item) async {
    if (_optimisticUpdate) {
      final previousState = state;
      state = state.copyWith(
        items: [item, ...state.items],
        error: null,
      );

      try {
        final createdItem = await _repository.create(item);
        state = state.copyWith(
          items: _replaceById(state.items, _getId(item), createdItem),
          error: null,
        );
      } catch (error) {
        state = previousState.copyWith(error: _readableError(error));
      }
      return;
    }

    try {
      final createdItem = await _repository.create(item);
      state = state.copyWith(
        items: [createdItem, ...state.items],
        error: null,
      );
    } catch (error) {
      state = state.copyWith(error: _readableError(error));
    }
  }

  /// Updates the item identified by [id].
  ///
  /// The local list is updated by matching [id] against each item with `getId`.
  /// With optimistic updates enabled, the local item changes immediately and is
  /// rolled back if the repository fails.
  Future<void> update(ID id, T item) async {
    if (_optimisticUpdate) {
      final previousState = state;
      state = state.copyWith(
        items: _replaceById(state.items, id, item),
        error: null,
      );

      try {
        final updatedItem = await _repository.update(id, item);
        state = state.copyWith(
          items: _replaceById(state.items, id, updatedItem),
          error: null,
        );
      } catch (error) {
        state = previousState.copyWith(error: _readableError(error));
      }
      return;
    }

    try {
      final updatedItem = await _repository.update(id, item);
      state = state.copyWith(
        items: _replaceById(state.items, id, updatedItem),
        error: null,
      );
    } catch (error) {
      state = state.copyWith(error: _readableError(error));
    }
  }

  /// Deletes the item identified by [id].
  ///
  /// With optimistic updates enabled, the item is removed immediately and
  /// restored if the repository fails. Without optimistic updates, the item is
  /// removed only after the repository succeeds.
  Future<void> delete(ID id) async {
    if (_optimisticUpdate) {
      final previousState = state;
      state = state.copyWith(
        items: state.items.where((item) => _getId(item) != id).toList(),
        error: null,
      );

      try {
        await _repository.delete(id);
        state = state.copyWith(error: null);
      } catch (error) {
        state = previousState.copyWith(error: _readableError(error));
      }
      return;
    }

    try {
      await _repository.delete(id);
      state = state.copyWith(
        items: state.items.where((item) => _getId(item) != id).toList(),
        error: null,
      );
    } catch (error) {
      state = state.copyWith(error: _readableError(error));
    }
  }

  /// Clears the current error message without changing items or pagination.
  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Resets state to the initial empty value.
  ///
  /// This does not call the repository. Call [fetchInitial] after reset when
  /// you want to load data again.
  void reset() {
    state = CrudState<T>(page: _paginationConfig.initialPage);
  }

  List<T> _replaceById(List<T> items, ID id, T replacement) {
    return [
      for (final item in items) _getId(item) == id ? replacement : item,
    ];
  }

  String _readableError(Object error) {
    if (error is CrudException) {
      return error.message;
    }

    return error.toString();
  }
}
