import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';

abstract interface class IDashboardRepository {
  Future<ApiResult<List<Project>>> getProjects();

  Future<ApiResult<Project>> getProject(String id);

  /// Mutations announce [ProjectsChanged] on success.
  Future<ApiResult<ApiMessage>> createProject(ProjectRequest request);

  Future<ApiResult<ApiMessage>> updateProject(String id, ProjectRequest request);

  /// The backend also deletes the project's tasks, comments and activity.
  Future<ApiResult<ApiMessage>> deleteProject(String id);

  /// Everyone who can be added to a project team.
  Future<ApiResult<List<User>>> getUsers();
}
