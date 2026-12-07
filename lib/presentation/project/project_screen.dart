import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/activity/activity_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/project/project_cubit.dart';
import 'package:front_end_flutter_tracker/data/repository/activity/activity_repository.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/activity/activity_panel.dart';
import 'package:front_end_flutter_tracker/presentation/dashboard/dashboard_screen.dart';
import 'package:front_end_flutter_tracker/presentation/reusable_widgets.dart/load_state_builder.dart';
import 'package:front_end_flutter_tracker/presentation/reusable_widgets.dart/user_avatar.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

class ProjectScreen extends StatelessWidget {
  const ProjectScreen({required this.projectId, super.key});

  final String projectId;

  @override
  Widget build(BuildContext context) {
    final sl = DependencyInjectionManager.sl;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ProjectCubit(repository: sl<IDashboardRepository>(), projectId: projectId)..load(),
        ),
        BlocProvider(
          create: (_) => ActivityCubit(repository: sl<IActivityRepository>(), projectId: projectId)..load(),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: LoadStateBuilder<ProjectCubit, Project>(builder: (_, project) => _ProjectDetails(project)),
              ),
            ),
            if (constraints.maxWidth >= DashboardScreen.activityBreakpoint)
              const SizedBox(width: ActivityPanel.width, child: ActivityPanel()),
          ],
        ),
      ),
    );
  }
}

class _ProjectDetails extends StatelessWidget {
  const _ProjectDetails(this.project);

  final Project project;

  @override
  Widget build(BuildContext context) {
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(project.name, style: AppTypography.headlineSmall()),
        if (project.description.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(project.description, style: AppTypography.bodyMedium(color: colors.mono005)),
        ],
        const SizedBox(height: 24),
        Text(l10n.team_members(project.teamMembers.length), style: AppTypography.titleMedium()),
        const SizedBox(height: 8),
        for (final member in project.teamMembers)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                UserAvatar(user: member, size: 32),
                const SizedBox(width: 12),
                Text(member.fullName, style: AppTypography.bodyMedium()),
                const SizedBox(width: 8),
                Text(member.email, style: AppTypography.bodySmall(color: colors.mono005)),
              ],
            ),
          ),
      ],
    );
  }
}
