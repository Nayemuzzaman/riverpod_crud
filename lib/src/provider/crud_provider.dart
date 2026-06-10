import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../notifier/crud_notifier.dart';
import '../pagination/pagination_config.dart';
import '../repository/crud_repository.dart';
import '../state/crud_state.dart';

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
