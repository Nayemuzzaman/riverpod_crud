import 'package:riverpod_crud/riverpod_crud.dart';

class User {
  final int id;
  final String name;

  const User({
    required this.id,
    required this.name,
  });

  User copyWith({
    int? id,
    String? name,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is User && other.id == id && other.name == name;
  }

  @override
  int get hashCode => Object.hash(id, name);
}

class FakeUserRepository implements CrudRepository<User, int> {
  FakeUserRepository({
    List<User>? users,
    this.shouldThrowOnFetch = false,
    this.shouldThrowOnDelete = false,
  }) : _users = [...?users];

  final List<User> _users;
  bool shouldThrowOnFetch;
  bool shouldThrowOnDelete;

  @override
  Future<List<User>> fetch({
    int page = 1,
    int limit = 20,
  }) async {
    if (shouldThrowOnFetch) {
      throw const CrudException('Unable to fetch users');
    }

    final start = (page - 1) * limit;
    if (start >= _users.length) {
      return [];
    }

    final end = start + limit;
    return _users.sublist(start, end > _users.length ? _users.length : end);
  }

  @override
  Future<User> create(User item) async {
    _users.insert(0, item);
    return item;
  }

  @override
  Future<User> update(int id, User item) async {
    final index = _users.indexWhere((user) => user.id == id);
    if (index == -1) {
      throw const CrudException('User not found');
    }

    _users[index] = item;
    return item;
  }

  @override
  Future<void> delete(int id) async {
    if (shouldThrowOnDelete) {
      throw const CrudException('Unable to delete user');
    }

    _users.removeWhere((user) => user.id == id);
  }
}
