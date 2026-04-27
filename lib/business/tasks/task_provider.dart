/// Task board provider and state management for the Kanban board.
///
/// This provider manages all tasks in memory and persists them using the [TaskRepository].
/// Tasks are only stored locally (not synced to a backend) and are lost if the app is deleted or reinstalled.
/// The provider supports adding, editing, moving, deleting, and commenting on tasks, as well as scheduling reminders.
///
/// All new tasks are added to the "To Do" column by default.
///
/// Persistence is handled by the repository, which may use local storage (e.g., SharedPreferences, Hive, etc.).
/// If you want cloud sync or true caching, you must implement a backend or remote data source.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:polymarq_flutter_assessment/core/constant/providers.dart';
import 'package:polymarq_flutter_assessment/core/services/reminder_scheduler.dart';
import 'package:polymarq_flutter_assessment/data/repository_impl/repository/task_impl.dart';
import 'package:polymarq_flutter_assessment/domain/models/tasks/task_item.dart';

final taskBoardProvider = AsyncNotifierProvider<TaskBoardNotifier, List<TaskItem>>(TaskBoardNotifier.new);

/// Notifier for managing the list of tasks and all board actions.
///
/// Handles all business logic for the Kanban board, including:
/// - Adding, editing, deleting, and moving tasks
/// - Adding comments and activity history
/// - Scheduling and cancelling reminders
/// - Sorting tasks by due date, priority, and title
///
/// Tasks are persisted locally via the [TaskRepository].
class TaskBoardNotifier extends AsyncNotifier<List<TaskItem>> {
  late final TaskRepository _repository = ref.read(taskRepositoryProvider);
  late final ReminderScheduler _reminderScheduler = ref.read(reminderSchedulerProvider);

  @override
  Future<List<TaskItem>> build() async {
    return _sort(await _repository.loadTasks());
  }

  Future<void> addComment(String taskId, String text) async {
    final current = [...?state.asData?.value];
    final commentText = text.trim();
    if (current.isEmpty || commentText.isEmpty) {
      return;
    }

    final index = current.indexWhere((task) => task.id == taskId);
    if (index == -1) {
      return;
    }

    final task = current[index];
    current[index] = task.copyWith(
      comments: [
        ...task.comments,
        TaskComment(id: _nextId('comment'), author: 'You', text: commentText, createdAt: DateTime.now()),
      ],
      history: [...task.history, _activity('Added a new comment to the task.')],
    );

    await _persist(current);
  }

  Future<void> addTask(TaskDraft draft) async {
    final current = [...?state.asData?.value];
    final newTask = TaskItem(
      id: _nextId('task'),
      title: draft.title,
      description: draft.description,
      status: TaskLane.todo,
      priority: draft.priority,
      dueDate: draft.dueDate,
      reminderScheduled: draft.reminderScheduled,
      comments: const [],
      history: [_activity('Task created.')],
    );
    current.add(newTask);
    await _persist(current);
    if (draft.reminderScheduled && draft.dueDate != null) {
      await _reminderScheduler.scheduleTaskReminder(newTask);
    }
  }

  Future<void> updateTask(String taskId, TaskDraft draft) async {
    final current = [...?state.asData?.value];
    final index = current.indexWhere((task) => task.id == taskId);
    if (index == -1) return;
    final old = current[index];
    final updated = TaskItem(
      id: old.id,
      title: draft.title,
      description: draft.description,
      status: old.status,
      priority: draft.priority,
      dueDate: draft.dueDate,
      reminderScheduled: draft.reminderScheduled,
      comments: old.comments,
      history: [...old.history, _activity('Task updated.')],
    );
    current[index] = updated;
    await _persist(current);
    if (draft.reminderScheduled && draft.dueDate != null) {
      await _reminderScheduler.scheduleTaskReminder(updated);
    } else {
      await _reminderScheduler.cancelTaskReminder(updated.id);
    }
  }

  Future<void> deleteTask(String taskId) async {
    final current = [...?state.asData?.value];
    current.removeWhere((task) => task.id == taskId);
    await _reminderScheduler.cancelTaskReminder(taskId);
    await _persist(current);
  }

  Future<void> moveTask(String taskId, TaskLane lane) async {
    final current = [...?state.asData?.value];
    final index = current.indexWhere((task) => task.id == taskId);
    if (index == -1) {
      return;
    }

    final task = current[index];
    if (task.status == lane) {
      return;
    }

    current[index] = task.copyWith(
      status: lane,
      reminderScheduled: lane == TaskLane.done ? false : task.reminderScheduled,
      history: [...task.history, _activity('Moved to ${lane.label}.')],
    );

    if (lane == TaskLane.done) {
      await _reminderScheduler.cancelTaskReminder(taskId);
    }

    await _persist(current);
  }

  TaskActivity _activity(String message) {
    return TaskActivity(id: _nextId('activity'), message: message, createdAt: DateTime.now());
  }

  String _nextId(String prefix) {
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}';
  }

  Future<void> _persist(List<TaskItem> tasks) async {
    final sorted = _sort(tasks);
    state = AsyncData(sorted);
    await _repository.saveTasks(sorted);
  }

  List<TaskItem> _sort(List<TaskItem> tasks) {
    final sorted = [...tasks];
    sorted.sort((left, right) {
      final dueComparison = switch ((left.dueDate, right.dueDate)) {
        (final leftDate?, final rightDate?) => leftDate.compareTo(rightDate),
        (null, null) => 0,
        (null, _) => 1,
        (_, null) => -1,
      };

      if (dueComparison != 0) {
        return dueComparison;
      }

      final priorityComparison = left.priority.weight.compareTo(right.priority.weight);
      if (priorityComparison != 0) {
        return priorityComparison;
      }

      return left.title.compareTo(right.title);
    });
    return sorted;
  }
}
