import 'package:polymarq_flutter_assessment/domain/models/tasks/task_item.dart';

class TaskRemoteDataSource {
  List<TaskItem> seedTasks() {
    final now = DateTime.now();

    return [
      TaskItem(
        id: 'task-1',
        title: 'Triage overflow hotspot alerts',
        description:
            'Review incoming reports from the eastern corridor and turn the worst cases into dispatch-ready jobs.\n- **Escalate** blocked pickup routes\n- _Prepare a summary_ for morning operations',
        status: TaskLane.todo,
        priority: TaskPriority.critical,
        dueDate: now.add(const Duration(hours: 12)),
        reminderScheduled: true,
        comments: [
          TaskComment(
            id: 'comment-1',
            author: 'Ops Lead',
            text: 'Start with sites that have two missed pickups in a row.',
            createdAt: now.subtract(const Duration(hours: 5)),
          ),
        ],
        history: [
          TaskActivity(
            id: 'activity-1',
            message: 'Task created from overnight incident digest.',
            createdAt: now.subtract(const Duration(hours: 8)),
          ),
          TaskActivity(
            id: 'activity-2',
            message: 'Reminder scheduled for 30 minutes before due time.',
            createdAt: now.subtract(const Duration(hours: 7)),
          ),
        ],
      ),
      TaskItem(
        id: 'task-2',
        title: 'Refresh field agent route cards',
        description:
            'Update the route cards so drivers see the new smart-bin density map in-app.',
        status: TaskLane.inProgress,
        priority: TaskPriority.high,
        dueDate: now.add(const Duration(days: 1, hours: 4)),
        reminderScheduled: true,
        comments: [
          TaskComment(
            id: 'comment-2',
            author: 'Dispatch',
            text: 'The west zone map needs the landfill detour highlighted.',
            createdAt: now.subtract(const Duration(hours: 3)),
          ),
        ],
        history: [
          TaskActivity(
            id: 'activity-3',
            message: 'Task created by product operations.',
            createdAt: now.subtract(const Duration(days: 1)),
          ),
          TaskActivity(
            id: 'activity-4',
            message: 'Moved to In Progress after design handoff.',
            createdAt: now.subtract(const Duration(hours: 6)),
          ),
        ],
      ),
      TaskItem(
        id: 'task-3',
        title: 'Verify cleanup completion photos',
        description:
            'Compare driver uploads with the incident checklist and mark follow-up locations.\n- Missing signs\n- Damaged lids',
        status: TaskLane.done,
        priority: TaskPriority.medium,
        dueDate: now.subtract(const Duration(hours: 4)),
        comments: const [],
        history: [
          TaskActivity(
            id: 'activity-5',
            message: 'Completed after supervisor sign-off.',
            createdAt: now.subtract(const Duration(hours: 2)),
          ),
        ],
      ),
    ];
  }
}
