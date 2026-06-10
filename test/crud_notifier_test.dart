import 'package:riverpod_crud/riverpod_crud.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_user_repository.dart';

void main() {
  CrudNotifier<User, int> createNotifier(
    FakeUserRepository repository, {
    PaginationConfig paginationConfig = const PaginationConfig(limit: 2),
    bool optimisticUpdate = true,
  }) {
    return CrudNotifier<User, int>(
      repository: repository,
      getId: (user) => user.id,
      paginationConfig: paginationConfig,
      optimisticUpdate: optimisticUpdate,
    );
  }

  group('CrudNotifier', () {
    test('initial fetch success', () async {
      final repository = FakeUserRepository(
        users: const [
          User(id: 1, name: 'Ada'),
          User(id: 2, name: 'Grace'),
          User(id: 3, name: 'Linus'),
        ],
      );
      final notifier = createNotifier(repository);

      await notifier.fetchInitial();

      expect(notifier.state.items, const [
        User(id: 1, name: 'Ada'),
        User(id: 2, name: 'Grace'),
      ]);
      expect(notifier.state.isLoading, isFalse);
      expect(notifier.state.page, 1);
      expect(notifier.state.hasMore, isTrue);
      expect(notifier.state.error, isNull);
    });

    test('refresh success', () async {
      final repository = FakeUserRepository(
        users: const [
          User(id: 1, name: 'Ada'),
          User(id: 2, name: 'Grace'),
          User(id: 3, name: 'Linus'),
        ],
      );
      final notifier = createNotifier(repository);

      await notifier.fetchInitial();
      await notifier.loadMore();
      await notifier.refresh();

      expect(notifier.state.items, const [
        User(id: 1, name: 'Ada'),
        User(id: 2, name: 'Grace'),
      ]);
      expect(notifier.state.isRefreshing, isFalse);
      expect(notifier.state.page, 1);
      expect(notifier.state.error, isNull);
    });

    test('load more success', () async {
      final repository = FakeUserRepository(
        users: const [
          User(id: 1, name: 'Ada'),
          User(id: 2, name: 'Grace'),
          User(id: 3, name: 'Linus'),
        ],
      );
      final notifier = createNotifier(repository);

      await notifier.fetchInitial();
      await notifier.loadMore();

      expect(notifier.state.items, const [
        User(id: 1, name: 'Ada'),
        User(id: 2, name: 'Grace'),
        User(id: 3, name: 'Linus'),
      ]);
      expect(notifier.state.isLoadingMore, isFalse);
      expect(notifier.state.page, 2);
      expect(notifier.state.hasMore, isFalse);
    });

    test('create success', () async {
      final repository = FakeUserRepository(
        users: const [User(id: 1, name: 'Ada')],
      );
      final notifier = createNotifier(repository, optimisticUpdate: false);

      await notifier.fetchInitial();
      await notifier.create(const User(id: 2, name: 'Grace'));

      expect(notifier.state.items.first, const User(id: 2, name: 'Grace'));
      expect(notifier.state.error, isNull);
    });

    test('update success', () async {
      final repository = FakeUserRepository(
        users: const [User(id: 1, name: 'Ada')],
      );
      final notifier = createNotifier(repository, optimisticUpdate: false);

      await notifier.fetchInitial();
      await notifier.update(1, const User(id: 1, name: 'Ada Lovelace'));

      expect(notifier.state.items.single.name, 'Ada Lovelace');
      expect(notifier.state.error, isNull);
    });

    test('delete success', () async {
      final repository = FakeUserRepository(
        users: const [
          User(id: 1, name: 'Ada'),
          User(id: 2, name: 'Grace'),
        ],
      );
      final notifier = createNotifier(repository, optimisticUpdate: false);

      await notifier.fetchInitial();
      await notifier.delete(1);

      expect(notifier.state.items, const [User(id: 2, name: 'Grace')]);
      expect(notifier.state.error, isNull);
    });

    test('repository error updates state.error', () async {
      final repository = FakeUserRepository(shouldThrowOnFetch: true);
      final notifier = createNotifier(repository);

      await notifier.fetchInitial();

      expect(notifier.state.items, isEmpty);
      expect(notifier.state.isLoading, isFalse);
      expect(notifier.state.error, 'Unable to fetch users');
    });

    test('optimistic delete rollback on failure', () async {
      final repository = FakeUserRepository(
        users: const [
          User(id: 1, name: 'Ada'),
          User(id: 2, name: 'Grace'),
        ],
        shouldThrowOnDelete: true,
      );
      final notifier = createNotifier(repository);

      await notifier.fetchInitial();
      await notifier.delete(1);

      expect(notifier.state.items, const [
        User(id: 1, name: 'Ada'),
        User(id: 2, name: 'Grace'),
      ]);
      expect(notifier.state.error, 'Unable to delete user');
    });
  });
}
