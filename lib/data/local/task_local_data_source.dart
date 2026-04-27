import 'package:hive/hive.dart';
import 'package:polymarq_flutter_assessment/domain/models/tasks/task_item.dart';
import 'task_item_adapter.dart';

/// Local data source for TaskItem using Hive
class TaskLocalDataSource {
  static const String boxName = 'task_items';
  final Box<TaskItem> _box;

  TaskLocalDataSource._(this._box);

  /// Initializes Hive and opens the box. Registers all adapters.
  static Future<TaskLocalDataSource> init() async {
    Hive.registerAdapter(TaskItemAdapter());
    Hive.registerAdapter(TaskLaneAdapter());
    Hive.registerAdapter(TaskPriorityAdapter());
    Hive.registerAdapter(TaskCommentAdapter());
    Hive.registerAdapter(TaskActivityAdapter());
    final box = await Hive.openBox<TaskItem>(boxName);
    return TaskLocalDataSource._(box);
  }

  /// Get all tasks
  List<TaskItem> getAll() => _box.values.toList();

  /// Get a task by id
  TaskItem? getById(String id) => _box.get(id);

  /// Add or update a task
  Future<void> put(TaskItem task) => _box.put(task.id, task);

  /// Delete a task by id
  Future<void> delete(String id) => _box.delete(id);

  /// Clear all tasks
  Future<void> clear() => _box.clear();
}
