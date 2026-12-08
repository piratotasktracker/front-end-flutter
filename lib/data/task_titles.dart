import 'package:flutter/foundation.dart';

/// Names of the tasks opened so far, for breadcrumbs.
class TaskTitles extends ValueNotifier<Map<String, String>> {
  TaskTitles() : super(const {});

  void remember(String id, String name) {
    if (value[id] != name) {
      value = {...value, id: name};
    }
  }

  void clear() => value = const {};
}
