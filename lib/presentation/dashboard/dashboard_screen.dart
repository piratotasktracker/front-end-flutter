import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/activity/activity_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/my_tasks/my_tasks_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/projects/projects_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/session/session_cubit.dart';
import 'package:front_end_flutter_tracker/data/data_events.dart';
import 'package:front_end_flutter_tracker/data/repository/activity/activity_repository.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';
import 'package:front_end_flutter_tracker/data/repository/tasks/task_repository.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/activity/activity_panel.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_button.dart';
import 'package:front_end_flutter_tracker/presentation/dashboard/widgets/my_tasks/my_tasks_widget.dart';
import 'package:front_end_flutter_tracker/presentation/dashboard/widgets/projects/create_project_dialog.dart';
import 'package:front_end_flutter_tracker/presentation/dashboard/widgets/projects/projects_widget.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  /// Below this width the activity panel is hidden to leave room for content.
  static const activityBreakpoint = 1100.0;

  @override
  Widget build(BuildContext context) {
    final sl = DependencyInjectionManager.sl;
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ProjectsCubit(repository: sl<IDashboardRepository>())..load()),
        BlocProvider(
          create: (_) => MyTasksCubit(repository: sl<ITaskRepository>(), reloadOn: sl<DataEvents>().stream)..load(),
        ),
        BlocProvider(
          create: (_) =>
              ActivityCubit(repository: sl<IActivityRepository>(), reloadOn: sl<DataEvents>().stream)..load(),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Expanded(child: _DashboardContent()),
            if (constraints.maxWidth >= activityBreakpoint)
              const SizedBox(width: ActivityPanel.width, child: ActivityPanel()),
          ],
        ),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent();

  Future<void> _refresh(BuildContext context) => Future.wait([
        context.read<ProjectsCubit>().load(),
        context.read<MyTasksCubit>().load(),
        context.read<ActivityCubit>().load(),
      ]);

  Future<void> _createProject(BuildContext context, String creatorId) async {
    if (await showCreateProjectDialog(context, creatorId: creatorId) && context.mounted) {
      context.read<ProjectsCubit>().load();
      context.read<ActivityCubit>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final creatorId = context.select<SessionCubit, String?>(
      (session) => session.state.can(Permission.canCreateProjects) ? session.state.user?.id : null,
    );
    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Text(l10n.projects, style: AppTypography.titleLarge()),
                const SizedBox(width: 16),
                if (creatorId != null)
                  AppButton.outlined(
                    label: l10n.create,
                    size: AppButtonSize.small,
                    onPressed: () => _createProject(context, creatorId),
                  ),
              ],
            ),
          ),
          const ProjectsWidget(),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.my_tasks, style: AppTypography.titleLarge()),
          ),
          const MyTasksWidget(),
        ],
      ),
    );
  }
}
