import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/load_cubit.dart';
import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/repository/tasks/task_repository.dart';

class ProjectTasksCubit extends LoadCubit<List<Task>> {
  ProjectTasksCubit({required this.repository, required this.projectId, super.reloadOn});

  final ITaskRepository repository;
  final String projectId;

  @override
  Future<ApiResult<List<Task>>> fetch() => repository.getProjectTasks(projectId);
}
