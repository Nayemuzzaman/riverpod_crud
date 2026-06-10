import 'package:riverpod/riverpod.dart';
import 'package:riverpod_crud/riverpod_crud.dart';
import 'package:test/test.dart';

import 'fake_user_repository.dart';

void main() {
  CrudTestHarness createHarness(
    FakeUserRepository repository, {
    PaginationConfig paginationConfig = const PaginationConfig(limit: 2),
    bool optimisticUpdate = true,
  }) {
    final provider = crudNotifierProvider<User, int>(
      repository: repository,
      getId: (user) => user.id,
      paginationConfig: paginationConfig,
      optimisticUpdate: optimisticUpdate,
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);

    return CrudTestHarness(
      container: container,
      provider: provider,
      notifier: container.read(provider.notifier),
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
      final harness = createHarness(repository);

      await harness.notifier.fetchInitial();

      final state = harness.state;
      expect(state.items, const [
        User(id: 1, name: 'Ada'),
        User(id: 2, name: 'Grace'),
      ]);
      expect(state.isLoading, isFalse);
      expect(state.page, 1);
      expect(state.hasMore, isTrue);
      expect(state.error, isNull);
    });

    test('refresh success', () async {
      final repository = FakeUserRepository(
        users: const [
          User(id: 1, name: 'Ada'),
          User(id: 2, name: 'Grace'),
          User(id: 3, name: 'Linus'),
        ],
      );
      final harness = createHarness(repository);

      await harness.notifier.fetchInitial();
      await harness.notifier.loadMore();
      await harness.notifier.refresh();

      final state = harness.state;
      expect(state.items, const [
        User(id: 1, name: 'Ada'),
        User(id: 2, name: 'Grace'),
      ]);
      expect(state.isRefreshing, isFalse);
      expect(state.page, 1);
      expect(state.error, isNull);
    });

    test('load more success', () async {
      final repository = FakeUserRepository(
        users: const [
          User(id: 1, name: 'Ada'),
          User(id: 2, name: 'Grace'),
          User(id: 3, name: 'Linus'),
        ],
      );
      final harness = createHarness(repository);

      await harness.notifier.fetchInitial();
      await harness.notifier.loadMore();

      final state = harness.state;
      expect(state.items, const [
        User(id: 1, name: 'Ada'),
        User(id: 2, name: 'Grace'),
        User(id: 3, name: 'Linus'),
      ]);
      expect(state.isLoadingMore, isFalse);
      expect(state.page, 2);
      expect(state.hasMore, isFalse);
    });

    test('create success', () async {
      final repository = FakeUserRepository(
        users: const [User(id: 1, name: 'Ada')],
      );
      final harness = createHarness(repository, optimisticUpdate: false);

      await harness.notifier.fetchInitial();
      await harness.notifier.create(const User(id: 2, name: 'Grace'));

      final state = harness.state;
      expect(state.items.first, const User(id: 2, name: 'Grace'));
      expect(state.error, isNull);
    });

    test('update success', () async {
      final repository = FakeUserRepository(
        users: const [User(id: 1, name: 'Ada')],
      );
      final harness = createHarness(repository, optimisticUpdate: false);

      await harness.notifier.fetchInitial();
      await harness.notifier.update(1, const User(id: 1, name: 'Ada Lovelace'));

      final state = harness.state;
      expect(state.items.single.name, 'Ada Lovelace');
      expect(state.error, isNull);
    });

    test('delete success', () async {
      final repository = FakeUserRepository(
        users: const [
          User(id: 1, name: 'Ada'),
          User(id: 2, name: 'Grace'),
        ],
      );
      final harness = createHarness(repository, optimisticUpdate: false);

      await harness.notifier.fetchInitial();
      await harness.notifier.delete(1);

      final state = harness.state;
      expect(state.items, const [User(id: 2, name: 'Grace')]);
      expect(state.error, isNull);
    });

    test('repository error updates state.error', () async {
      final repository = FakeUserRepository(shouldThrowOnFetch: true);
      final harness = createHarness(repository);

      await harness.notifier.fetchInitial();

      final state = harness.state;
      expect(state.items, isEmpty);
      expect(state.isLoading, isFalse);
      expect(state.error, 'Unable to fetch users');
    });

    test('optimistic delete rollback on failure', () async {
      final repository = FakeUserRepository(
        users: const [
          User(id: 1, name: 'Ada'),
          User(id: 2, name: 'Grace'),
        ],
        shouldThrowOnDelete: true,
      );
      final harness = createHarness(repository);

      await harness.notifier.fetchInitial();
      await harness.notifier.delete(1);

      final state = harness.state;
      expect(state.items, const [
        User(id: 1, name: 'Ada'),
        User(id: 2, name: 'Grace'),
      ]);
      expect(state.error, 'Unable to delete user');
    });
  });
}

class CrudTestHarness {
  const CrudTestHarness({
    required this.container,
    required this.provider,
    required this.notifier,
  });

  final ProviderContainer container;
  final NotifierProvider<CrudNotifier<User, int>, CrudState<User>> provider;
  final CrudNotifier<User, int> notifier;

  CrudState<User> get state => container.read(provider);
}
