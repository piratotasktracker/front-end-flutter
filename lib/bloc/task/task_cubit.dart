import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/load_cubit.dart';
import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/repository/tasks/task_repository.dart';

class TaskCubit extends LoadCubit<Task> {
  TaskCubit({required this.repository, required this.taskId, super.reloadOn});

  final ITaskRepository repository;
  final String taskId;

  @override
  Future<ApiResult<Task>> fetch() => repository.getTask(taskId);
}
