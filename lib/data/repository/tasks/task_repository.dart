import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/data_events.dart';
import 'package:front_end_flutter_tracker/data/rest_client.dart';
import 'package:front_end_flutter_tracker/data/task_titles.dart';

/// Mutations announce themselves on [DataEvents] when they succeed.
abstract interface class ITaskRepository {
  /// Tasks assigned to the signed-in user.
  Future<ApiResult<List<Task>>> getMyTasks();

  Future<ApiResult<List<Task>>> getProjectTasks(String projectId);

  Future<ApiResult<Task>> getTask(String id);

  Future<ApiResult<ApiMessage>> createTask(TaskRequest request);

  Future<ApiResult<ApiMessage>> updateTask(Task task, TaskRequest request);

  Future<ApiResult<ApiMessage>> deleteTask(Task task);
}

class TaskRepository implements ITaskRepository {
  const TaskRepository({required this.apiClient, required this.events, required this.titles});

  final ApiClient apiClient;
  final DataEvents events;
  final TaskTitles titles;

  @override
  Future<ApiResult<List<Task>>> getMyTasks() => guardApi(apiClient.getMyTasks);

  @override
  Future<ApiResult<List<Task>>> getProjectTasks(String projectId) =>
      guardApi(() => apiClient.getProjectTasks(projectId));

  @override
  Future<ApiResult<Task>> getTask(String id) => guardApi(() async {
        final task = await apiClient.getTask(id);
        titles.remember(task.id, task.name);
        return task;
      });

  @override
  Future<ApiResult<ApiMessage>> createTask(TaskRequest request) => guardApi(() async {
        final message = await apiClient.createTask(request);
        events.add(TaskCreated(projectId: request.projectId));
        return message;
      });

  @override
  Future<ApiResult<ApiMessage>> updateTask(Task task, TaskRequest request) => guardApi(() async {
        final message = await apiClient.updateTask(task.id, request);
        events.add(TaskUpdated(taskId: task.id, projectId: request.projectId, previousProjectId: task.projectId));
        return message;
      });

  @override
  Future<ApiResult<ApiMessage>> deleteTask(Task task) => guardApi(() async {
        final message = await apiClient.deleteTask(task.id);
        events.add(TaskDeleted(taskId: task.id, projectId: task.projectId));
        return message;
      });
}
