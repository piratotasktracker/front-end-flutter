import 'package:bloc/bloc.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/repository/tasks/task_repository.dart';

typedef TaskActionsState = ({bool busy, bool deleted, ApiMessage? error});

/// Quick changes and deletion on the task page. The page reloads the task
/// from the repository's [TaskUpdated] event.
class TaskActionsCubit extends Cubit<TaskActionsState> {
  TaskActionsCubit({required this.repository}) : super((busy: false, deleted: false, error: null));

  final ITaskRepository repository;

  Future<void> update(Task task, TaskRequest request) =>
      _run(() => repository.updateTask(task, request), deleted: false);

  Future<void> delete(Task task) => _run(() => repository.deleteTask(task), deleted: true);

  Future<void> _run(Future<ApiResult<ApiMessage>> Function() action, {required bool deleted}) async {
    if (state.busy || state.deleted) {
      return;
    }
    emit((busy: true, deleted: false, error: null));
    final result = await action();
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      ApiSuccess() => (busy: false, deleted: deleted, error: null),
      ApiFailure(:final error) => (busy: false, deleted: false, error: error),
    });
  }
}
