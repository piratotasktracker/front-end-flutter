import 'package:bloc/bloc.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';

enum CreateProjectStatus { editing, submitting, created }

typedef CreateProjectState = ({CreateProjectStatus status, ApiMessage? error});

class CreateProjectCubit extends Cubit<CreateProjectState> {
  CreateProjectCubit({required this.repository, required this.creatorId})
      : super((status: CreateProjectStatus.editing, error: null));

  final IDashboardRepository repository;

  /// Added to the team so the creator sees the project even without admin rights.
  final String creatorId;

  Future<void> submit({required String name, required String description}) async {
    if (state.status != CreateProjectStatus.editing) {
      return;
    }
    emit((status: CreateProjectStatus.submitting, error: null));
    final result = await repository.createProject(
      ProjectRequest(name: name, description: description, teamMembers: [creatorId]),
    );
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      ApiSuccess() => (status: CreateProjectStatus.created, error: null),
      ApiFailure(:final error) => (status: CreateProjectStatus.editing, error: error),
    });
  }
}
