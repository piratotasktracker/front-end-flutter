import 'package:task_tracker_shared/task_tracker_shared.dart';

enum TaskSort { newest, oldest, name }

/// Tasks whose name, status or assignee contains [query] (case-insensitive),
/// ordered by [sort].
List<Task> queryTasks(List<Task> tasks, {String query = '', TaskSort sort = TaskSort.newest}) {
  final needle = query.trim().toLowerCase();
  bool matches(Task task) =>
      needle.isEmpty ||
      [task.name, task.status, task.assignee?.fullName].any((value) => value?.toLowerCase().contains(needle) ?? false);
  // ISO-8601 timestamps from the backend order correctly as strings.
  final result = tasks.where(matches).toList();
  switch (sort) {
    case TaskSort.newest:
      result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    case TaskSort.oldest:
      result.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    case TaskSort.name:
      result.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }
  return result;
}
