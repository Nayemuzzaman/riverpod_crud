import 'package:riverpod/riverpod.dart';

import '../notifier/crud_notifier.dart';
import '../pagination/pagination_config.dart';
import '../repository/crud_repository.dart';
import '../state/crud_state.dart';

/// Creates a [StateNotifierProvider] for a [CrudNotifier].
///
/// Use this helper in Flutter or Dart Riverpod apps when you want a concise
/// provider declaration for one model type. The provider automatically calls
/// `fetchInitial()` when the notifier is created.
///
/// [repository] performs data operations. [getId] extracts a unique ID from
/// each item so the notifier can update and delete items in local state.
/// [paginationConfig] controls page-based loading. [optimisticUpdate] enables
/// immediate local create, update, and delete changes with rollback on failure.
StateNotifierProvider<CrudNotifier<T, ID>, CrudState<T>>
    crudNotifierProvider<T, ID>({
  required CrudRepository<T, ID> repository,
  required ID Function(T item) getId,
  PaginationConfig paginationConfig = const PaginationConfig(),
  bool optimisticUpdate = true,
}) {
  return StateNotifierProvider<CrudNotifier<T, ID>, CrudState<T>>(
    (ref) => CrudNotifier<T, ID>(
      repository: repository,
      getId: getId,
      paginationConfig: paginationConfig,
      optimisticUpdate: optimisticUpdate,
    )..fetchInitial(),
  );
}
