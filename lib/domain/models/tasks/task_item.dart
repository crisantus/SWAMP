enum TaskLane { todo, inProgress, done }

enum TaskPriority { critical, high, medium, low }

class TaskDraft {
  const TaskDraft({
    required this.title,
    required this.description,
    required this.priority,
    this.dueDate,
    this.reminderScheduled = false,
  });

  final String title;
  final String description;
  final TaskPriority priority;
  final DateTime? dueDate;
  final bool reminderScheduled;
}

class TaskComment {
  const TaskComment({
    required this.id,
    required this.author,
    required this.text,
    required this.createdAt,
  });

  factory TaskComment.fromJson(Map<String, dynamic> json) {
    return TaskComment(
      id: json['id'] as String,
      author: json['author'] as String,
      text: json['text'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;
  final String author;
  final String text;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'author': author,
    'text': text,
    'createdAt': createdAt.toIso8601String(),
  };
}

class TaskActivity {
  const TaskActivity({
    required this.id,
    required this.message,
    required this.createdAt,
  });

  factory TaskActivity.fromJson(Map<String, dynamic> json) {
    return TaskActivity(
      id: json['id'] as String,
      message: json['message'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;
  final String message;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'message': message,
    'createdAt': createdAt.toIso8601String(),
  };
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.comments,
    required this.history,
    this.dueDate,
    this.reminderScheduled = false,
  });

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    return TaskItem(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      status: TaskLane.values.byName(json['status'] as String),
      priority: TaskPriority.values.byName(json['priority'] as String),
      dueDate: json['dueDate'] == null
          ? null
          : DateTime.parse(json['dueDate'] as String),
      reminderScheduled: json['reminderScheduled'] as bool? ?? false,
      comments: (json['comments'] as List<dynamic>? ?? const [])
          .map((item) => TaskComment.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      history: (json['history'] as List<dynamic>? ?? const [])
          .map((item) => TaskActivity.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  final String id;
  final String title;
  final String description;
  final TaskLane status;
  final TaskPriority priority;
  final DateTime? dueDate;
  final bool reminderScheduled;
  final List<TaskComment> comments;
  final List<TaskActivity> history;

  bool get isOverdue =>
      dueDate != null &&
      dueDate!.isBefore(DateTime.now()) &&
      status != TaskLane.done;

  TaskItem copyWith({
    String? title,
    String? description,
    TaskLane? status,
    TaskPriority? priority,
    DateTime? dueDate,
    bool clearDueDate = false,
    bool? reminderScheduled,
    List<TaskComment>? comments,
    List<TaskActivity>? history,
  }) {
    return TaskItem(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      reminderScheduled: reminderScheduled ?? this.reminderScheduled,
      comments: comments ?? this.comments,
      history: history ?? this.history,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'status': status.name,
    'priority': priority.name,
    'dueDate': dueDate?.toIso8601String(),
    'reminderScheduled': reminderScheduled,
    'comments': comments.map((comment) => comment.toJson()).toList(),
    'history': history.map((entry) => entry.toJson()).toList(),
  };
}

extension TaskLaneLabel on TaskLane {
  String get label {
    switch (this) {
      case TaskLane.todo:
        return 'To Do';
      case TaskLane.inProgress:
        return 'In Progress';
      case TaskLane.done:
        return 'Done';
    }
  }
}

extension TaskPriorityLabel on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.critical:
        return 'Critical';
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }

  int get weight {
    switch (this) {
      case TaskPriority.critical:
        return 0;
      case TaskPriority.high:
        return 1;
      case TaskPriority.medium:
        return 2;
      case TaskPriority.low:
        return 3;
    }
  }
}
