/// Defines the data operations required by [CrudNotifier].
///
/// Implement this abstraction in your app's repository layer. The repository
/// can talk to any data source, such as a REST API, GraphQL client, local
/// database, or in-memory fake for tests.
abstract class CrudRepository<T, ID> {
  /// Fetches a page of items.
  ///
  /// [page] starts at 1 by default. [limit] controls the maximum number of
  /// items requested for the page. Return fewer than [limit] items when there
  /// are no more pages.
  Future<List<T>> fetch({
    int page = 1,
    int limit = 20,
  });

  /// Creates [item] in the data source and returns the created item.
  ///
  /// The returned item may include server-generated fields, such as an ID or
  /// timestamps.
  Future<T> create(T item);

  /// Updates the item identified by [id] and returns the updated item.
  ///
  /// Use [id] to locate the existing record in your data source.
  Future<T> update(ID id, T item);

  /// Deletes the item identified by [id].
  ///
  /// Complete normally when the delete succeeds. Throw an exception when the
  /// repository cannot delete the item.
  Future<void> delete(ID id);
}
