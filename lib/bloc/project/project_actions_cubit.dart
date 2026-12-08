import 'package:bloc/bloc.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';

typedef ProjectActionsState = ({bool busy, bool deleted, ApiMessage? error});

class ProjectActionsCubit extends Cubit<ProjectActionsState> {
  ProjectActionsCubit({required this.repository}) : super((busy: false, deleted: false, error: null));

  final IDashboardRepository repository;

  Future<void> delete(Project project) async {
    if (state.busy || state.deleted) {
      return;
    }
    emit((busy: true, deleted: false, error: null));
    final result = await repository.deleteProject(project.id);
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      ApiSuccess() => (busy: false, deleted: true, error: null),
      ApiFailure(:final error) => (busy: false, deleted: false, error: error),
    });
  }
}
