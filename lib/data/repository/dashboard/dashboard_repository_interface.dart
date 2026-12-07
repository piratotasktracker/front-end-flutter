import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';

abstract interface class IDashboardRepository {
  Future<ApiResult<List<Project>>> getProjects();

  Future<ApiResult<Project>> getProject(String id);

  Future<ApiResult<ApiMessage>> createProject(ProjectRequest request);

  Future<ApiResult<List<Task>>> getMyTasks();
}
