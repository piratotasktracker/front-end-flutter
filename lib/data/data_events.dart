import 'dart:async';

/// Changes made in one place that other screens show, so they can reload
/// without knowing who made them.
sealed class DataEvent {
  const DataEvent();

  /// Whether a screen of [projectId] shows what changed.
  bool affectsProject(String projectId);
}

final class TaskCreated extends DataEvent {
  const TaskCreated({required this.projectId});

  final String projectId;

  @override
  bool affectsProject(String projectId) => projectId == this.projectId;
}

final class TaskUpdated extends DataEvent {
  const TaskUpdated({required this.taskId, required this.projectId, required this.previousProjectId});

  final String taskId;
  final String projectId;

  /// Differs from [projectId] when the task moved to another project.
  final String previousProjectId;

  @override
  bool affectsProject(String projectId) => projectId == this.projectId || projectId == previousProjectId;
}

final class TaskDeleted extends DataEvent {
  const TaskDeleted({required this.taskId, required this.projectId});

  final String taskId;
  final String projectId;

  @override
  bool affectsProject(String projectId) => projectId == this.projectId;
}

/// A project created, edited or deleted; [projectId] is null for a new one.
final class ProjectsChanged extends DataEvent {
  const ProjectsChanged({this.projectId, this.deleted = false});

  final String? projectId;
  final bool deleted;

  @override
  bool affectsProject(String projectId) => projectId == this.projectId;
}

/// A comment added to or removed from a task; the activity feed shows them.
final class CommentsChanged extends DataEvent {
  const CommentsChanged({required this.taskId, required this.projectId});

  final String taskId;
  final String projectId;

  @override
  bool affectsProject(String projectId) => projectId == this.projectId;
}

class DataEvents {
  final _controller = StreamController<DataEvent>.broadcast();

  Stream<DataEvent> get stream => _controller.stream;

  void add(DataEvent event) => _controller.add(event);
}
