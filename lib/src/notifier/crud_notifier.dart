import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../exception/crud_exception.dart';
import '../pagination/pagination_config.dart';
import '../repository/crud_repository.dart';
import '../state/crud_state.dart';

class CrudNotifier<T, ID> extends StateNotifier<CrudState<T>> {
  CrudNotifier({
    required CrudRepository<T, ID> repository,
    required ID Function(T item) getId,
    PaginationConfig paginationConfig = const PaginationConfig(),
    bool optimisticUpdate = true,
  })  : _repository = repository,
        _getId = getId,
        _paginationConfig = paginationConfig,
        _optimisticUpdate = optimisticUpdate,
        super(CrudState<T>(page: paginationConfig.initialPage));

  final CrudRepository<T, ID> _repository;
  final ID Function(T item) _getId;
  final PaginationConfig _paginationConfig;
  final bool _optimisticUpdate;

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

  void clearError() {
    state = state.copyWith(error: null);
  }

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
