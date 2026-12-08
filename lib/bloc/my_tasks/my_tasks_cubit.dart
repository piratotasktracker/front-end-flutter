import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/load_cubit.dart';
import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';

class MyTasksCubit extends LoadCubit<List<Task>> {
  MyTasksCubit({required this.repository});

  final IDashboardRepository repository;

  @override
  Future<ApiResult<List<Task>>> fetch() => repository.getMyTasks();
}
