import 'package:bloc/bloc.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/repository/tasks/task_repository.dart';

enum TaskFormStatus { editing, submitting, saved }

typedef TaskFormState = ({TaskFormStatus status, ApiMessage? error});

/// Creates a task, or updates [task] when it is set.
class TaskFormCubit extends Cubit<TaskFormState> {
  TaskFormCubit({required this.repository, this.task}) : super((status: TaskFormStatus.editing, error: null));

  final ITaskRepository repository;
  final Task? task;

  Future<void> submit(TaskRequest request) async {
    if (state.status != TaskFormStatus.editing) {
      return;
    }
    emit((status: TaskFormStatus.submitting, error: null));
    final existing = task;
    final result =
        existing == null ? await repository.createTask(request) : await repository.updateTask(existing, request);
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      ApiSuccess() => (status: TaskFormStatus.saved, error: null),
      ApiFailure(:final error) => (status: TaskFormStatus.editing, error: error),
    });
  }
}
