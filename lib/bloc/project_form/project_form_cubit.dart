import 'package:bloc/bloc.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';

enum ProjectFormStatus { editing, submitting, saved }

typedef ProjectFormState = ({ProjectFormStatus status, ApiMessage? error});

/// Creates a project, or updates [project] when it is set.
class ProjectFormCubit extends Cubit<ProjectFormState> {
  ProjectFormCubit({required this.repository, this.project}) : super((status: ProjectFormStatus.editing, error: null));

  final IDashboardRepository repository;
  final Project? project;

  Future<void> submit(ProjectRequest request) async {
    if (state.status != ProjectFormStatus.editing) {
      return;
    }
    emit((status: ProjectFormStatus.submitting, error: null));
    final existing = project;
    final result = existing == null
        ? await repository.createProject(request)
        : await repository.updateProject(existing.id, request);
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      ApiSuccess() => (status: ProjectFormStatus.saved, error: null),
      ApiFailure(:final error) => (status: ProjectFormStatus.editing, error: error),
    });
  }
}
