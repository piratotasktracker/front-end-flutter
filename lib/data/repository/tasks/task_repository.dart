import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/data_events.dart';
import 'package:front_end_flutter_tracker/data/rest_client.dart';

abstract interface class ITaskRepository {
  /// Tasks assigned to the signed-in user.
  Future<ApiResult<List<Task>>> getMyTasks();

  Future<ApiResult<List<Task>>> getProjectTasks(String projectId);

  /// Announces [TaskCreated] on success.
  Future<ApiResult<ApiMessage>> createTask(TaskRequest request);
}

class TaskRepository implements ITaskRepository {
  const TaskRepository({required this.apiClient, required this.events});

  final ApiClient apiClient;
  final DataEvents events;

  @override
  Future<ApiResult<List<Task>>> getMyTasks() => guardApi(apiClient.getMyTasks);

  @override
  Future<ApiResult<List<Task>>> getProjectTasks(String projectId) =>
      guardApi(() => apiClient.getProjectTasks(projectId));

  @override
  Future<ApiResult<ApiMessage>> createTask(TaskRequest request) => guardApi(() async {
        final message = await apiClient.createTask(request);
        events.add(TaskCreated(projectId: request.projectId));
        return message;
      });
}
