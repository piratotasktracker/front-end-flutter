import 'package:flutter/foundation.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

/// Names of the projects loaded so far, so breadcrumbs can show a project's
/// name without fetching it again.
class ProjectTitles extends ValueNotifier<Map<String, String>> {
  ProjectTitles() : super(const {});

  void rememberAll(Iterable<Project> projects) {
    final next = {...value, for (final project in projects) project.id: project.name};
    if (!mapEquals(next, value)) {
      value = next;
    }
  }

  void forget(String id) {
    if (value.containsKey(id)) {
      value = {...value}..remove(id);
    }
  }

  void clear() => value = const {};
}
