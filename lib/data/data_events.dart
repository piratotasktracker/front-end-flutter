import 'dart:async';

/// Changes made in one place that other screens show, so they can reload
/// without knowing who made them.
sealed class DataEvent {
  const DataEvent();

  /// The project the change belongs to.
  String get projectId;
}

final class TaskCreated extends DataEvent {
  const TaskCreated({required this.projectId});

  @override
  final String projectId;
}

class DataEvents {
  final _controller = StreamController<DataEvent>.broadcast();

  Stream<DataEvent> get stream => _controller.stream;

  void add(DataEvent event) => _controller.add(event);
}
