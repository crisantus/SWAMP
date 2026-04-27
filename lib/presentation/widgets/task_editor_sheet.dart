import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:polymarq_flutter_assessment/core/theme/theme.dart';
import 'package:polymarq_flutter_assessment/domain/models/tasks/task_item.dart';
import 'package:polymarq_flutter_assessment/presentation/widgets/task_description_preview.dart';
import 'package:polymarq_flutter_assessment/shared/widgets/section_card.dart';

/// Shows a modal bottom sheet for creating or editing a task.
/// Returns a [TaskDraft] if the user submits the form, or null if cancelled.
Future<TaskDraft?> showTaskEditorSheet(BuildContext context, {TaskItem? existingTask}) {
  return showModalBottomSheet<TaskDraft>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => TaskEditorSheet(existingTask: existingTask),
  );
}

/// The main widget for the task editor sheet.
/// If [existingTask] is provided, the sheet is in edit mode.
class TaskEditorSheet extends StatefulWidget {
  const TaskEditorSheet({super.key, this.existingTask});

  final TaskItem? existingTask;

  @override
  State<TaskEditorSheet> createState() => _TaskEditorSheetState();
}

/// State for [TaskEditorSheet].
class _TaskEditorSheetState extends State<TaskEditorSheet> {
  // Controllers for form fields
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  // Task properties
  late TaskPriority _priority;
  late DateTime? _dueDate;
  late bool _reminderScheduled;
  // Form key for validation
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // If editing, prefill fields with existing task data
    final task = widget.existingTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController = TextEditingController(text: task?.description ?? '')..addListener(_handleDescriptionChanged);
    _priority = task?.priority ?? TaskPriority.high;
    _dueDate = task?.dueDate;
    _reminderScheduled = task?.reminderScheduled ?? true;
  }

  @override
  void dispose() {
    // Clean up controllers and listeners
    _titleController.dispose();
    _descriptionController
      ..removeListener(_handleDescriptionChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final bottomInset = mediaQuery.viewInsets.bottom;
    final isEditing = widget.existingTask != null;

    // Main sheet layout
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, bottomInset + 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: mediaQuery.size.height * 0.9, maxWidth: 720),
          child: SectionCard(
            child: SizedBox(
              width: double.infinity,
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header row with title and close button
                      Row(
                        children: [
                          Expanded(child: Text(isEditing ? 'Edit task' : 'Create task', style: context.textTheme.headlineMedium)),
                          IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Formatting hint
                      Text('Use lightweight formatting: `**bold**`, `_italic_`, and bullet lines with `- `.', style: context.textTheme.bodySmall),
                      const SizedBox(height: 18),
                      // Task title input
                      TextFormField(
                        controller: _titleController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'Task title'),
                        validator: (value) {
                          if (value == null || value.trim().length < 4) {
                            return 'Give the task a clear title.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      // Task description input
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 5,
                        decoration: const InputDecoration(labelText: 'Description', alignLabelWithHint: true),
                      ),
                      const SizedBox(height: 12),
                      // Quick formatting chips
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ActionChip(label: const Text('Bold'), onPressed: () => _appendFormatting('**bold**')),
                          ActionChip(label: const Text('Italic'), onPressed: () => _appendFormatting('_note_')),
                          ActionChip(label: const Text('Bullet'), onPressed: () => _appendFormatting('- item')),
                        ],
                      ),
                      const SizedBox(height: 18),
                      // Live preview of description formatting
                      SectionCard(
                        color: AppColors.surfaceMuted,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Rich text preview', style: context.textTheme.titleMedium),
                            const SizedBox(height: 10),
                            TaskDescriptionPreview(text: _descriptionController.text),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      // Priority and due date fields
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final stackVertically = constraints.maxWidth < 520;
                          // Priority dropdown
                          final priorityField = DropdownButtonFormField<TaskPriority>(
                            initialValue: _priority,
                            decoration: const InputDecoration(labelText: 'Priority'),
                            items: TaskPriority.values
                                .map((priority) => DropdownMenuItem(value: priority, child: Text(priority.label)))
                                .toList(growable: false),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _priority = value);
                              }
                            },
                          );
                          // Due date picker button
                          final dueDateButton = OutlinedButton.icon(
                            onPressed: _pickDueDate,
                            icon: const Icon(Icons.event_outlined),
                            label: Text(_dueDate == null ? 'Set due date' : DateFormat('EEE, d MMM • h:mm a').format(_dueDate!)),
                          );

                          if (stackVertically) {
                            // Stack vertically on small screens
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                priorityField,
                                const SizedBox(height: 12),
                                SizedBox(width: double.infinity, child: dueDateButton),
                              ],
                            );
                          }

                          // Row layout for wide screens
                          return Row(
                            children: [
                              Expanded(child: priorityField),
                              const SizedBox(width: 12),
                              Expanded(child: dueDateButton),
                            ],
                          );
                        },
                      ),
                      // Reminder toggle and clear date if due date is set
                      if (_dueDate != null) ...[
                        const SizedBox(height: 12),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final stackVertically = constraints.maxWidth < 560;
                            // Toggle for scheduling reminder
                            final reminderToggle = SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              value: _reminderScheduled,
                              title: const Text('Schedule reminder'),
                              subtitle: const Text('Marks this task for due-date notifications.'),
                              onChanged: (value) {
                                setState(() => _reminderScheduled = value);
                              },
                            );
                            // Button to clear due date
                            final clearButton = TextButton(onPressed: () => setState(() => _dueDate = null), child: const Text('Clear date'));

                            if (stackVertically) {
                              // Stack vertically on small screens
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  reminderToggle,
                                  Align(alignment: Alignment.centerRight, child: clearButton),
                                ],
                              );
                            }

                            // Row layout for wide screens
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: reminderToggle),
                                const SizedBox(width: 12),
                                clearButton,
                              ],
                            );
                          },
                        ),
                      ],
                      const SizedBox(height: 18),
                      // Submit button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _submit,
                          icon: const Icon(Icons.check_circle_outline),
                          label: Text(isEditing ? 'Save changes' : 'Create task'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Appends formatting text to the description field.
  void _appendFormatting(String value) {
    final current = _descriptionController.text.trimRight();
    final suffix = current.isEmpty ? value : '\n$value';
    _descriptionController.text = '$current$suffix';
    _descriptionController.selection = TextSelection.fromPosition(TextPosition(offset: _descriptionController.text.length));
  }

  /// Updates the preview when the description changes.
  void _handleDescriptionChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  /// Shows date and time pickers and sets the due date.
  Future<void> _pickDueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (!mounted || date == null) {
      return;
    }

    final time = await showTimePicker(context: context, initialTime: _dueDate == null ? TimeOfDay.now() : TimeOfDay.fromDateTime(_dueDate!));
    if (!mounted || time == null) {
      return;
    }

    setState(() {
      _dueDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  /// Validates the form and returns the [TaskDraft] if valid.
  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      TaskDraft(
        title: _titleController.text,
        description: _descriptionController.text,
        priority: _priority,
        dueDate: _dueDate,
        reminderScheduled: _reminderScheduled,
      ),
    );
  }
}
