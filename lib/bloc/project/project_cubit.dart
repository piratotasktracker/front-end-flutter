import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/load_cubit.dart';
import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';

class ProjectCubit extends LoadCubit<Project> {
  ProjectCubit({required this.repository, required this.projectId, super.reloadOn});

  final IDashboardRepository repository;
  final String projectId;

  @override
  Future<ApiResult<Project>> fetch() => repository.getProject(projectId);
}
