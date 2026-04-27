import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:polymarq_flutter_assessment/business/tasks/task_provider.dart';
import 'package:polymarq_flutter_assessment/core/theme/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:polymarq_flutter_assessment/domain/models/tasks/task_item.dart';
import 'package:polymarq_flutter_assessment/presentation/widgets/task_description_preview.dart';
import 'package:polymarq_flutter_assessment/presentation/widgets/task_editor_sheet.dart';
import 'package:polymarq_flutter_assessment/shared/widgets/section_card.dart';
import 'package:polymarq_flutter_assessment/shared/widgets/metrics_card.dart';
import 'package:polymarq_flutter_assessment/presentation/widgets/tasks/task_lane_column.dart';

@RoutePage()
/// Main Kanban board screen for tasks.
class TaskBoardScreen extends ConsumerWidget {
  const TaskBoardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(taskBoardProvider);
    return tasksAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Task board failed to load: $error')),
      data: (tasks) => _buildMainBoard(context, ref, tasks),
    );
  }

  Widget _buildMainBoard(BuildContext context, WidgetRef ref, List<TaskItem> tasks) {
    final compactHeader = MediaQuery.sizeOf(context).height < 760;
    final todo = tasks.where((t) => t.status == TaskLane.todo).length;
    final inProgress = tasks.where((t) => t.status == TaskLane.inProgress).length;
    final done = tasks.where((t) => t.status == TaskLane.done).length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 80),
          MetricsCard(
            title: 'Task Board Summary',
            color: Colors.deepPurple.shade50,
            metrics: [
              Row(
                children: [
                  buildMetricBox(context, 'To Do', todo, Colors.orange),
                  const SizedBox(width: 12),
                  buildMetricBox(context, 'In Progress', inProgress, Colors.blue),
                  const SizedBox(width: 12),
                  buildMetricBox(context, 'Done', done, Colors.green),
                  const SizedBox(width: 12),
                  buildMetricBox(context, 'Total', tasks.length, Colors.deepPurple),
                ],
              ),
            ],
          ),
           SizedBox(height: 20),
          _buildHeader(context, ref, compactHeader),
          const SizedBox(height: 14),

          const SizedBox(height: 18),
          Expanded(child: _buildColumns(context, ref, tasks)),
        ],
      ),
    );
  }

  Widget buildMetricBox(BuildContext context, String label, int value, Color color) {
    // Use a darker shade for text if possible, else fallback to the color itself
    final textColor = _getDarkerColor(color);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: color.withOpacity(0.13), borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Text(
              '$value',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: textColor)),
          ],
        ),
      ),
    );
  }

  Color _getDarkerColor(Color color) {
    // If it's a MaterialColor, use shade700, else darken manually
    if (color is MaterialColor) {
      return color[700]!;
    }
    // Otherwise, darken the color
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness - 0.25).clamp(0.0, 1.0)).toColor();
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, bool compactHeader) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      runSpacing: 12,
      spacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Task board', style: context.textTheme.headlineMedium),
            if (!compactHeader) ...[
              const SizedBox(height: 6),
              Text('Create, drag, prioritize, and discuss work items with production-style board interactions.', style: context.textTheme.bodyMedium),
            ],
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton.icon(onPressed: () => _showCreateTaskSheet(context, ref), icon: const Icon(Icons.add), label: const Text('New task')),
          ],
        ),
      ],
    );
  }

  Widget _buildColumns(BuildContext context, WidgetRef ref, List<TaskItem> tasks) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = TaskLane.values
            .map(
              (lane) => TaskLaneColumn(
                lane: lane,
                tasks: tasks.where((task) => task.status == lane).toList(),
                onMoveTask: (taskId) async {
                  await ref.read(taskBoardProvider.notifier).moveTask(taskId, lane);
                },
                onOpenTask: (task) => _showTaskDetails(context, ref, task),
              ),
            )
            .toList(growable: false);

        if (constraints.maxWidth >= 980) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = 0; index < columns.length; index++) ...[
                Expanded(child: columns[index]),
                if (index != columns.length - 1) const SizedBox(width: 16),
              ],
            ],
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var index = 0; index < columns.length; index++) ...[
                SizedBox(width: 340, child: columns[index]),
                if (index != columns.length - 1) const SizedBox(width: 16),
              ],
            ],
          ),
        );
      },
    );
  }

  /// Shows the sheet to create a new task and adds it if submitted.
  Future<void> _showCreateTaskSheet(BuildContext context, WidgetRef ref) async {
    final result = await showTaskEditorSheet(context);
    if (result == null) {
      return;
    }

    await ref.read(taskBoardProvider.notifier).addTask(result);
  }

  /// Shows the sheet to edit an existing task and updates it if submitted.
  Future<void> _showEditTaskSheet(BuildContext context, WidgetRef ref, TaskItem task) async {
    final result = await showTaskEditorSheet(context, existingTask: task);
    if (result == null) {
      return;
    }

    await ref.read(taskBoardProvider.notifier).updateTask(task.id, result);
  }

  /// Shows the details sheet for a task, with options to edit or delete.
  Future<void> _showTaskDetails(BuildContext context, WidgetRef ref, TaskItem task) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _TaskDetailsSheet(
          task: task,
          onDelete: () async {
            await ref.read(taskBoardProvider.notifier).deleteTask(task.id);
            if (sheetContext.mounted) {
              Navigator.of(sheetContext).pop();
            }
          },
          onEdit: () async {
            Navigator.of(sheetContext).pop();
            await _showEditTaskSheet(context, ref, task);
          },
        );
      },
    );
  }
}

class _TaskDetailsSheet extends ConsumerStatefulWidget {
  const _TaskDetailsSheet({required this.task, required this.onEdit, required this.onDelete});

  final TaskItem task;
  final Future<void> Function() onEdit;
  final Future<void> Function() onDelete;

  @override
  ConsumerState<_TaskDetailsSheet> createState() => _TaskDetailsSheetState();
}

class _TaskDetailsSheetState extends ConsumerState<_TaskDetailsSheet> {
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final task = ref
        .watch(taskBoardProvider)
        .maybeWhen(
          data: (tasks) => tasks.firstWhere((candidate) => candidate.id == widget.task.id, orElse: () => widget.task),
          orElse: () => widget.task,
        );
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, bottomInset + 16),
        child: SectionCard(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(task.title, style: context.textTheme.headlineMedium)),
                    IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close)),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(label: Text(task.status.label)),
                    Chip(label: Text(task.priority.label)),
                    Chip(label: Text(task.dueDate == null ? 'No due date' : DateFormat('EEE d MMM • h:mm a').format(task.dueDate!))),
                  ],
                ),
                const SizedBox(height: 18),
                SectionCard(
                  color: AppColors.surfaceMuted,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Description', style: context.textTheme.titleMedium),
                      const SizedBox(height: 10),
                      TaskDescriptionPreview(text: task.description),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(onPressed: widget.onEdit, icon: const Icon(Icons.edit_outlined), label: const Text('Edit')),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(onPressed: widget.onDelete, icon: const Icon(Icons.delete_outline), label: const Text('Delete')),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Show only the correct move button for each status
                if (task.status == TaskLane.todo)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Move to In Progress'),
                      onPressed: () async {
                        await ref.read(taskBoardProvider.notifier).moveTask(task.id, TaskLane.inProgress);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                    ),
                  ),
                if (task.status == TaskLane.inProgress)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Move to Done'),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.white),
                      onPressed: () async {
                        await ref.read(taskBoardProvider.notifier).moveTask(task.id, TaskLane.done);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                    ),
                  ),
                const SizedBox(height: 20),
                Text('Comments', style: context.textTheme.titleLarge),
                const SizedBox(height: 10),
                for (final comment in task.comments.reversed) ...[
                  SectionCard(
                    color: AppColors.surfaceMuted,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(comment.author, style: context.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(comment.text, style: context.textTheme.bodyMedium),
                        const SizedBox(height: 6),
                        Text(DateFormat('d MMM • h:mm a').format(comment.createdAt), style: context.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                TextField(
                  controller: _commentController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'Add a comment',
                    suffixIcon: IconButton(onPressed: _submitComment, icon: const Icon(Icons.send_outlined)),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Activity history', style: context.textTheme.titleLarge),
                const SizedBox(height: 10),
                for (final entry in task.history.reversed) ...[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.timeline_outlined),
                    title: Text(entry.message),
                    subtitle: Text(DateFormat('EEE d MMM • h:mm a').format(entry.createdAt)),
                  ),
                  const Divider(height: 1),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) {
      return;
    }

    await ref.read(taskBoardProvider.notifier).addComment(widget.task.id, text);
    _commentController.clear();
  }
}
