import 'package:hive/hive.dart';
import 'package:polymarq_flutter_assessment/domain/models/tasks/task_item.dart';

/// Hive adapter for TaskLane enum
class TaskLaneAdapter extends TypeAdapter<TaskLane> {
  @override
  final int typeId = 10;

  @override
  TaskLane read(BinaryReader reader) {
    return TaskLane.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, TaskLane obj) {
    writer.writeByte(obj.index);
  }
}

/// Hive adapter for TaskPriority enum
class TaskPriorityAdapter extends TypeAdapter<TaskPriority> {
  @override
  final int typeId = 11;

  @override
  TaskPriority read(BinaryReader reader) {
    return TaskPriority.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, TaskPriority obj) {
    writer.writeByte(obj.index);
  }
}

/// Hive adapter for TaskComment
class TaskCommentAdapter extends TypeAdapter<TaskComment> {
  @override
  final int typeId = 12;

  @override
  TaskComment read(BinaryReader reader) {
    return TaskComment(
      id: reader.readString(),
      author: reader.readString(),
      text: reader.readString(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, TaskComment obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.author);
    writer.writeString(obj.text);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
  }
}

/// Hive adapter for TaskActivity
class TaskActivityAdapter extends TypeAdapter<TaskActivity> {
  @override
  final int typeId = 13;

  @override
  TaskActivity read(BinaryReader reader) {
    return TaskActivity(id: reader.readString(), message: reader.readString(), createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()));
  }

  @override
  void write(BinaryWriter writer, TaskActivity obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.message);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
  }
}

/// Hive adapter for TaskItem
class TaskItemAdapter extends TypeAdapter<TaskItem> {
  @override
  final int typeId = 14;

  @override
  TaskItem read(BinaryReader reader) {
    return TaskItem(
      id: reader.readString(),
      title: reader.readString(),
      description: reader.readString(),
      status: TaskLane.values[reader.readByte()],
      priority: TaskPriority.values[reader.readByte()],
      dueDate: reader.readBool() ? DateTime.fromMillisecondsSinceEpoch(reader.readInt()) : null,
      reminderScheduled: reader.readBool(),
      comments: reader.readList().cast<TaskComment>(),
      history: reader.readList().cast<TaskActivity>(),
    );
  }

  @override
  void write(BinaryWriter writer, TaskItem obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.title);
    writer.writeString(obj.description);
    writer.writeByte(obj.status.index);
    writer.writeByte(obj.priority.index);
    writer.writeBool(obj.dueDate != null);
    if (obj.dueDate != null) writer.writeInt(obj.dueDate!.millisecondsSinceEpoch);
    writer.writeBool(obj.reminderScheduled);
    writer.writeList(obj.comments);
    writer.writeList(obj.history);
  }
}
