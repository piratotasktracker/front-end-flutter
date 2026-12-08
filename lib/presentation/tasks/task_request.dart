import 'package:task_tracker_shared/task_tracker_shared.dart';

/// Updates replace the whole task, so quick changes start from its current
/// values.
extension TaskRequestOf on Task {
  TaskRequest toRequest() => TaskRequest(
        name: name,
        description: description,
        status: status,
        projectId: projectId,
        assigneeId: assigneeId,
        linkedTasks: [for (final linked in linkedTasks) linked.id],
      );

  TaskRequest withStatus(String status) => TaskRequest(
        name: name,
        description: description,
        status: status,
        projectId: projectId,
        assigneeId: assigneeId,
        linkedTasks: [for (final linked in linkedTasks) linked.id],
      );

  TaskRequest withAssignee(String? assigneeId) => TaskRequest(
        name: name,
        description: description,
        status: status,
        projectId: projectId,
        assigneeId: assigneeId,
        linkedTasks: [for (final linked in linkedTasks) linked.id],
      );
}
