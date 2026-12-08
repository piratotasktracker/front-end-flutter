import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/session/session_cubit.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_button.dart';
import 'package:front_end_flutter_tracker/presentation/tasks/create_task_dialog.dart';
import 'package:front_end_flutter_tracker/router.dart';

class CreateNewTaskWidget extends StatelessWidget {
  const CreateNewTaskWidget({required this.location, super.key});

  /// Preselects the project when this is a project page.
  final String location;

  @override
  Widget build(BuildContext context) {
    final allowed = context.select((SessionCubit session) => session.state.can(Permission.canCreateTasks));
    if (!allowed) {
      return const SizedBox.shrink();
    }
    return AppButton.filled(
      label: AppLocalizations.of(context)!.create_new_task,
      size: AppButtonSize.small,
      onPressed: () => showCreateTaskDialog(context, projectId: AppRoutes.projectIdOf(location)),
    );
  }
}
