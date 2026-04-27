import 'dart:convert';

import 'package:polymarq_flutter_assessment/data/remote_apis/remote/task_remote_data.dart';
import 'package:polymarq_flutter_assessment/domain/models/tasks/task_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class TaskRepository {
  Future<List<TaskItem>> loadTasks();

  Future<void> saveTasks(List<TaskItem> tasks);
}

class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl(this._sharedPreferences, this._remoteDataSource);

  static const _storageKey = 'assessment.task_board';

  final SharedPreferences _sharedPreferences;
  final TaskRemoteDataSource _remoteDataSource;

  @override
  Future<List<TaskItem>> loadTasks() async {
    final raw = _sharedPreferences.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return _remoteDataSource.seedTasks();
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => TaskItem.fromJson(item as Map<String, dynamic>))
          .toList(growable: false);
    } catch (_) {
      return _remoteDataSource.seedTasks();
    }
  }

  @override
  Future<void> saveTasks(List<TaskItem> tasks) async {
    final payload = jsonEncode(tasks.map((task) => task.toJson()).toList());
    await _sharedPreferences.setString(_storageKey, payload);
  }
}
