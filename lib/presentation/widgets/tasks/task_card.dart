import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:polymarq_flutter_assessment/domain/models/tasks/task_item.dart';
import 'package:polymarq_flutter_assessment/presentation/widgets/task_description_preview.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({required this.task, this.onTap, this.isDragging = false, super.key});
  final TaskItem task;
  final VoidCallback? onTap;
  final bool isDragging;

  @override
  Widget build(BuildContext context) {
    final tone = switch (task.priority) {
      TaskPriority.critical => Colors.red.shade100,
      TaskPriority.high => Colors.amber.shade100,
      TaskPriority.medium => Colors.blue.shade100,
      TaskPriority.low => Colors.grey.shade200,
    };
    final borderColor = switch (task.priority) {
      TaskPriority.critical => Colors.red,
      TaskPriority.high => Colors.amber,
      TaskPriority.medium => Colors.blue,
      TaskPriority.low => Colors.grey,
    };
    final dueDateLabel = task.dueDate == null ? 'No due date' : DateFormat('MMM d, yyyy  •  h:mm a').format(task.dueDate!);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor.withOpacity(0.5), width: 2),
            boxShadow: [
              BoxShadow(color: borderColor.withOpacity(0.18), blurRadius: 18, offset: const Offset(0, 8)),
              if (isDragging) const BoxShadow(color: Color(0x22000000), blurRadius: 20, offset: Offset(0, 12)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(task.title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              TaskDescriptionPreview(text: task.description, maxLines: 5),
              const SizedBox(height: 16),
              Text(dueDateLabel, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
