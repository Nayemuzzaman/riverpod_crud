## 0.0.2

### Changed

- Migrated to Riverpod 3.
- Replaced legacy StateNotifier API with Notifier-based implementation.
- Updated SDK constraint to Dart 3.6 or later.

### Fixed

- Fixed pub.dev dependency compatibility score for latest Riverpod.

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
