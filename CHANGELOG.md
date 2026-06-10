## 0.0.1

Initial release.

### Added

- Generic CRUD state management with Riverpod.
- `CrudRepository<T, ID>` abstraction.
- `CrudNotifier<T, ID>` for fetch, refresh, pagination, create, update, and delete operations.
- `CrudState<T>` for loading, refreshing, loading more, error, pagination, and item state.
- `PaginationConfig` for page and limit configuration.
- Optional optimistic updates.
- Example app with fake user CRUD.
- Unit tests for core CRUD behavior.
