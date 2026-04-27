import 'package:polymarq_flutter_assessment/domain/models/tasks/task_item.dart';

class DraggedTask {
  const DraggedTask({required this.taskId, required this.currentLane});

  final String taskId;
  final TaskLane currentLane;
}
