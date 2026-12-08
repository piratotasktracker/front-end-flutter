import 'package:bloc/bloc.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/repository/tasks/task_repository.dart';

enum CreateTaskStatus { editing, submitting, created }

typedef CreateTaskState = ({CreateTaskStatus status, ApiMessage? error});

class CreateTaskCubit extends Cubit<CreateTaskState> {
  CreateTaskCubit({required this.repository}) : super((status: CreateTaskStatus.editing, error: null));

  final ITaskRepository repository;

  Future<void> submit(TaskRequest request) async {
    if (state.status != CreateTaskStatus.editing) {
      return;
    }
    emit((status: CreateTaskStatus.submitting, error: null));
    final result = await repository.createTask(request);
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      ApiSuccess() => (status: CreateTaskStatus.created, error: null),
      ApiFailure(:final error) => (status: CreateTaskStatus.editing, error: error),
    });
  }
}
