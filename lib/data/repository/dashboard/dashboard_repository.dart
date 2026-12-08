import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/data_events.dart';
import 'package:front_end_flutter_tracker/data/project_titles.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';
import 'package:front_end_flutter_tracker/data/rest_client.dart';

class DashboardRepository implements IDashboardRepository {
  const DashboardRepository({required this.apiClient, required this.titles, required this.events});

  final ApiClient apiClient;
  final ProjectTitles titles;
  final DataEvents events;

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
  Future<ApiResult<ApiMessage>> createProject(ProjectRequest request) => guardApi(() async {
        final message = await apiClient.createProject(request);
        events.add(const ProjectsChanged());
        return message;
      });

  @override
  Future<ApiResult<ApiMessage>> updateProject(String id, ProjectRequest request) => guardApi(() async {
        final message = await apiClient.updateProject(id, request);
        events.add(ProjectsChanged(projectId: id));
        return message;
      });

  @override
  Future<ApiResult<ApiMessage>> deleteProject(String id) => guardApi(() async {
        final message = await apiClient.deleteProject(id);
        titles.forget(id);
        events.add(ProjectsChanged(projectId: id, deleted: true));
        return message;
      });

  @override
  Future<ApiResult<List<User>>> getUsers() => guardApi(apiClient.getUsers);
}
