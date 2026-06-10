abstract class CrudRepository<T, ID> {
  Future<List<T>> fetch({
    int page = 1,
    int limit = 20,
  });

  Future<T> create(T item);

  Future<T> update(ID id, T item);

  Future<void> delete(ID id);
}
