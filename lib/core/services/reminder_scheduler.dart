import 'dart:collection';

import 'package:polymarq_flutter_assessment/domain/models/tasks/task_item.dart';


abstract class ReminderScheduler {
  Future<void> scheduleTaskReminder(TaskItem task);

  Future<void> cancelTaskReminder(String taskId);

  bool isScheduled(String taskId);
}

class LocalReminderScheduler implements ReminderScheduler {
  final Set<String> _scheduledTaskIds = HashSet<String>();

  @override
  Future<void> cancelTaskReminder(String taskId) async {
    _scheduledTaskIds.remove(taskId);
  }

  @override
  bool isScheduled(String taskId) => _scheduledTaskIds.contains(taskId);

  @override
  Future<void> scheduleTaskReminder(TaskItem task) async {
    _scheduledTaskIds.add(task.id);
  }
}
