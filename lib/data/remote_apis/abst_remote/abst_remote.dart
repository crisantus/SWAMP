/// Abstract remote data source for CRUD operations on entities.
/// Implementations should provide remote (API) access for models like TaskItem or VerificationDocument.
abstract class AbstRemote<T> {
  /// Fetch all items from remote source
  Future<List<T>> fetchAll();

  /// Fetch a single item by id
  Future<T?> fetchById(String id);

  /// Create a new item remotely
  Future<T> create(T item);

  /// Update an existing item remotely
  Future<T> update(T item);

  /// Delete an item remotely by id
  Future<void> delete(String id);
}
