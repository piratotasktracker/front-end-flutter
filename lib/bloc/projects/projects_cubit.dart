import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/load_cubit.dart';
import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';

class ProjectsCubit extends LoadCubit<List<Project>> {
  ProjectsCubit({required this.repository, super.reloadOn});

  final IDashboardRepository repository;

  @override
  Future<ApiResult<List<Project>>> fetch() => repository.getProjects();
}
