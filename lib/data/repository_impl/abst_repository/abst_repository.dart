/// Abstract repository interface for CRUD operations, supporting both local and remote sources.
/// Implementations should coordinate between local (Hive) and remote (API) data sources.
abstract class AbstRepository<T> {
  /// Get all items (local-first, fallback to remote if needed)
  Future<List<T>> getAll();

  /// Get a single item by id
  Future<T?> getById(String id);

  /// Add or update an item
  Future<void> upsert(T item);

  /// Delete an item by id
  Future<void> delete(String id);
}
