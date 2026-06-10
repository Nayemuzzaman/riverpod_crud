# riverpod_crud

A lightweight Riverpod CRUD helper for Dart and Flutter projects. It reduces repeated state-management code for loading, errors, refresh, pagination, create, update, delete, and optimistic updates.

This package follows Clean Architecture with Repository Pattern and Riverpod-based state management.

## Architecture

```txt
UI Layer
-> Riverpod Provider / Notifier Layer
-> Repository Layer
-> Data Source Layer
-> API / Database
```

The core package is pure Dart and depends on `riverpod`, not Flutter. Flutter apps can consume it through `flutter_riverpod`.

## Installation

```yaml
dependencies:
  riverpod_crud: ^0.0.1
```

For Flutter UI integration, add `flutter_riverpod` in your app:

```yaml
dependencies:
  flutter_riverpod: ^2.6.1
```

## Basic Usage

```dart
class User {
  final int id;
  final String name;

  const User({required this.id, required this.name});
}
```

## Repository Example

```dart
class UserRepository implements CrudRepository<User, int> {
  @override
  Future<List<User>> fetch({int page = 1, int limit = 20}) async {
    return api.fetchUsers(page: page, limit: limit);
  }

  @override
  Future<User> create(User item) => api.createUser(item);

  @override
  Future<User> update(int id, User item) => api.updateUser(id, item);

  @override
  Future<void> delete(int id) => api.deleteUser(id);
}
```

## Provider Example

```dart
final usersProvider = crudNotifierProvider<User, int>(
  repository: UserRepository(),
  getId: (user) => user.id,
);
```

## UI Example

```dart
class UsersView extends ConsumerWidget {
  const UsersView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(usersProvider);
    final notifier = ref.read(usersProvider.notifier);

    if (state.isLoading) {
      return const CircularProgressIndicator();
    }

    return Column(
      children: [
        if (state.error != null) Text(state.error!),
        ElevatedButton(
          onPressed: notifier.refresh,
          child: const Text('Refresh'),
        ),
        Expanded(
          child: ListView(
            children: [
              for (final user in state.items)
                ListTile(
                  title: Text(user.name),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => notifier.delete(user.id),
                  ),
                ),
            ],
          ),
        ),
        ElevatedButton(
          onPressed: state.hasMore ? notifier.loadMore : null,
          child: const Text('Load more'),
        ),
      ],
    );
  }
}
```

## Pagination

Configure the initial page and page size with `PaginationConfig`.

```dart
final usersProvider = crudNotifierProvider<User, int>(
  repository: UserRepository(),
  getId: (user) => user.id,
  paginationConfig: const PaginationConfig(
    initialPage: 1,
    limit: 50,
  ),
);
```

`loadMore()` fetches the next page only when `state.hasMore` is `true`. The notifier marks `hasMore` as `false` when the fetched page contains fewer items than the configured limit.

## Optimistic Updates

Optimistic updates are enabled by default. The notifier updates the local list before the repository call finishes, then rolls back to the previous state if the repository throws.

```dart
final usersProvider = crudNotifierProvider<User, int>(
  repository: UserRepository(),
  getId: (user) => user.id,
  optimisticUpdate: true,
);
```

Disable optimism when you want the UI to change only after the repository succeeds.

```dart
final usersProvider = crudNotifierProvider<User, int>(
  repository: UserRepository(),
  getId: (user) => user.id,
  optimisticUpdate: false,
);
```

## Notifier API

```dart
final state = ref.watch(usersProvider);
final notifier = ref.read(usersProvider.notifier);

notifier.refresh();
notifier.loadMore();
notifier.create(user);
notifier.update(user.id, user);
notifier.delete(user.id);
notifier.clearError();
notifier.reset();
```

## Why Use This Package

- Keeps CRUD state handling consistent across models.
- Keeps API/database work behind repositories.
- Supports refresh and pagination without repeated notifier code.
- Supports optimistic create, update, and delete with rollback.
- Keeps the package lightweight and code-generation free.

## Roadmap

- Optional cache hooks.
- Cursor-based pagination support.
- Batch create, update, and delete helpers.
- Additional examples for REST and local database repositories.
