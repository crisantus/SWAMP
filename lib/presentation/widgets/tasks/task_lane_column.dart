import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:polymarq_flutter_assessment/core/theme/theme.dart';
import 'package:polymarq_flutter_assessment/domain/models/tasks/task_item.dart';

import 'package:polymarq_flutter_assessment/presentation/widgets/tasks/task_card.dart';
import 'package:polymarq_flutter_assessment/presentation/widgets/tasks/dragged_task.dart';
import 'package:polymarq_flutter_assessment/shared/widgets/section_card.dart';

class TaskLaneColumn extends StatelessWidget {
  const TaskLaneColumn({required this.lane, required this.tasks, required this.onMoveTask, required this.onOpenTask, super.key});

  final TaskLane lane;
  final List<TaskItem> tasks;
  final Future<void> Function(String taskId) onMoveTask;
  final ValueChanged<TaskItem> onOpenTask;

  @override
  Widget build(BuildContext context) {
    return DragTarget<DraggedTask>(
      onWillAcceptWithDetails: (details) => details.data.currentLane != lane,
      onAcceptWithDetails: (details) async {
        HapticFeedback.selectionClick();
        await onMoveTask(details.data.taskId);
      },
      builder: (context, candidateData, rejectedData) {
        final isActive = candidateData.isNotEmpty;
        return SectionCard(
          color: isActive ? AppColors.accentSoft : AppColors.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(lane.label, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.surfaceMuted,
                    child: Text(
                      '${tasks.length}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.ink, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(_laneDescription(lane), style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 16),
              Expanded(
                child: tasks.isEmpty
                    ? _EmptyLaneState(lane: lane, highlighted: isActive)
                    : ListView.separated(
                        itemCount: tasks.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final task = tasks[index];
                          return LongPressDraggable<DraggedTask>(
                            data: DraggedTask(taskId: task.id, currentLane: task.status),
                            feedback: SizedBox(width: 290, child: TaskCard(task: task, isDragging: true)),
                            childWhenDragging: Opacity(opacity: 0.35, child: TaskCard(task: task)),
                            onDragStarted: () => HapticFeedback.mediumImpact(),
                            child: TaskCard(task: task, onTap: () => onOpenTask(task)),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _laneDescription(TaskLane lane) {
    switch (lane) {
      case TaskLane.todo:
        return 'Ready for assignment and prioritisation.';
      case TaskLane.inProgress:
        return 'Actively moving through execution.';
      case TaskLane.done:
        return 'Completed and ready for audit history.';
    }
  }
}

class _EmptyLaneState extends StatelessWidget {
  const _EmptyLaneState({required this.lane, required this.highlighted});
  final TaskLane lane;
  final bool highlighted;
  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(color: highlighted ? AppColors.surface : AppColors.surfaceMuted),
      child: Center(child: Text('No tasks')),
    );
  }
}
