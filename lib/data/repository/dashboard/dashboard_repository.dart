import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/project_titles.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';
import 'package:front_end_flutter_tracker/data/rest_client.dart';

class DashboardRepository implements IDashboardRepository {
  const DashboardRepository({required this.apiClient, required this.titles});

  final ApiClient apiClient;
  final ProjectTitles titles;

  @override
  Future<ApiResult<List<Project>>> getProjects() => guardApi(() async {
        final projects = await apiClient.getProjects();
        titles.rememberAll(projects);
        return projects;
      });

  @override
  Future<ApiResult<Project>> getProject(String id) => guardApi(() async {
        final project = await apiClient.getProject(id);
        titles.rememberAll([project]);
        return project;
      });

  @override
  Future<ApiResult<ApiMessage>> createProject(ProjectRequest request) =>
      guardApi(() => apiClient.createProject(request));

  @override
  Future<ApiResult<List<Task>>> getMyTasks() => guardApi(apiClient.getMyTasks);
}
