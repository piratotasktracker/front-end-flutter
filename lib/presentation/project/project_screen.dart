import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/activity/activity_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/project/project_actions_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/project/project_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/session/session_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/project_tasks/project_tasks_cubit.dart';
import 'package:front_end_flutter_tracker/data/data_events.dart';
import 'package:front_end_flutter_tracker/data/repository/activity/activity_repository.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';
import 'package:front_end_flutter_tracker/data/repository/tasks/task_repository.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/activity/activity_panel.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_button.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_dialog.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_text_field.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_toast.dart';
import 'package:front_end_flutter_tracker/presentation/dashboard/dashboard_screen.dart';
import 'package:front_end_flutter_tracker/presentation/projects/project_form_dialog.dart';
import 'package:front_end_flutter_tracker/presentation/reusable_widgets.dart/load_state_builder.dart';
import 'package:front_end_flutter_tracker/presentation/reusable_widgets.dart/user_avatar.dart';
import 'package:front_end_flutter_tracker/presentation/tasks/task_query.dart';
import 'package:front_end_flutter_tracker/presentation/tasks/task_table.dart';
import 'package:front_end_flutter_tracker/router.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

class ProjectScreen extends StatelessWidget {
  const ProjectScreen({required this.projectId, super.key});

  final String projectId;

  @override
  Widget build(BuildContext context) {
    final sl = DependencyInjectionManager.sl;
    final changes = sl<DataEvents>().stream.where((event) => event.affectsProject(projectId));
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ProjectCubit(
            repository: sl<IDashboardRepository>(),
            projectId: projectId,
            reloadOn: changes.where((event) => event is ProjectsChanged && !event.deleted),
          )..load(),
        ),
        BlocProvider(create: (_) => ProjectActionsCubit(repository: sl<IDashboardRepository>())),
        BlocProvider(
          create: (_) =>
              ProjectTasksCubit(repository: sl<ITaskRepository>(), projectId: projectId, reloadOn: changes)..load(),
        ),
        BlocProvider(
          create: (_) =>
              ActivityCubit(repository: sl<IActivityRepository>(), projectId: projectId, reloadOn: changes)..load(),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: BlocListener<ProjectActionsCubit, ProjectActionsState>(
                listener: (context, state) {
                  final l10n = AppLocalizations.of(context)!;
                  if (state.deleted) {
                    AppToast.show(context, l10n.project_deleted, icon: 'trash-simple-fill');
                    context.go(AppRoutes.dashboard);
                  } else if (state.error case final error?) {
                    AppToast.show(context, error.result, icon: 'prohibit-fill');
                  }
                },
                child: const _ProjectContent(),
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

class _ProjectContent extends StatelessWidget {
  const _ProjectContent();

  Future<void> _refresh(BuildContext context) => Future.wait([
        context.read<ProjectCubit>().load(),
        context.read<ProjectTasksCubit>().load(),
        context.read<ActivityCubit>().load(),
      ]);

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          LoadStateBuilder<ProjectCubit, Project>(builder: (_, project) => _ProjectHeader(project)),
          const SizedBox(height: 24),
          const _ProjectTasks(),
        ],
      ),
    );
  }
}

class _ProjectHeader extends StatelessWidget {
  const _ProjectHeader(this.project);

  static const _maxAvatars = 10;

  final Project project;

  Future<void> _delete(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await AppDialog.show<bool>(
      context,
      AppDialog.confirm(
        title: l10n.delete_project,
        message: l10n.delete_project_confirm(project.name),
        confirmLabel: l10n.delete,
        cancelLabel: l10n.cancel,
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<ProjectActionsCubit>().delete(project);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    final l10n = AppLocalizations.of(context)!;
    final session = context.watch<SessionCubit>().state;
    final canUpdate = session.can(Permission.canUpdateProjects);
    final canDelete = session.can(Permission.canDeleteProjects);
    final busy = context.select<ProjectActionsCubit, bool>((cubit) => cubit.state.busy);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(project.name, style: AppTypography.titleLarge())),
            if (canUpdate) ...[
              const SizedBox(width: 16),
              AppButton.outlined(
                label: l10n.edit,
                icon: 'pencil-simple-fill',
                size: AppButtonSize.small,
                onPressed: busy ? null : () => showProjectFormDialog(context, project: project),
              ),
            ],
            if (canDelete) ...[
              const SizedBox(width: 8),
              AppIconButton(
                icon: 'trash-simple-fill',
                tooltip: l10n.delete_project,
                outlined: true,
                onPressed: busy ? null : () => _delete(context),
              ),
            ],
          ],
        ),
        if (project.description.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(project.description, style: AppTypography.bodyMedium(color: colors.mono005)),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            for (final member in project.teamMembers.take(_maxAvatars))
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Tooltip(message: member.fullName, child: UserAvatar(user: member, size: 24)),
              ),
            if (project.teamMembers.length > _maxAvatars)
              Tooltip(
                message: project.teamMembers.skip(_maxAvatars).map((member) => member.fullName).join('\n'),
                child: CircleAvatar(
                  radius: 12,
                  backgroundColor: colors.mono0012,
                  child: Text(
                    '+${project.teamMembers.length - _maxAvatars}',
                    style: AppTypography.bodySmall(color: colors.mono005),
                  ),
                ),
              ),
            const SizedBox(width: 8),
            Text(l10n.team_members(project.teamMembers.length), style: AppTypography.bodySmall(color: colors.mono005)),
          ],
        ),
      ],
    );
  }
}

class _ProjectTasks extends StatefulWidget {
  const _ProjectTasks();

  @override
  State<_ProjectTasks> createState() => _ProjectTasksState();
}

class _ProjectTasksState extends State<_ProjectTasks> {
  String _query = '';
  TaskSort _sort = TaskSort.newest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mutedStyle = AppTypography.bodyMedium(color: DependencyInjectionManager.sl<IAppColorScheme>().mono005);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(l10n.tasks, style: AppTypography.titleLarge()),
            const Spacer(),
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 250),
                child: AppTextField(
                  dense: true,
                  placeholder: l10n.search_task,
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
            ),
            const SizedBox(width: 24),
            _SortMenu(value: _sort, onChanged: (sort) => setState(() => _sort = sort)),
          ],
        ),
        const SizedBox(height: 24),
        LoadStateBuilder<ProjectTasksCubit, List<Task>>(
          builder: (context, tasks) {
            if (tasks.isEmpty) {
              return Text(l10n.no_project_tasks, style: mutedStyle);
            }
            final visible = queryTasks(tasks, query: _query, sort: _sort);
            if (visible.isEmpty) {
              return Text(l10n.no_tasks_found, style: mutedStyle);
            }
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: TaskTable(tasks: visible, showProject: false),
            );
          },
        ),
      ],
    );
  }
}

class _SortMenu extends StatelessWidget {
  const _SortMenu({required this.value, required this.onChanged});

  final TaskSort value;
  final ValueChanged<TaskSort> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String label(TaskSort sort) => switch (sort) {
          TaskSort.newest => l10n.sort_newest,
          TaskSort.oldest => l10n.sort_oldest,
          TaskSort.name => l10n.sort_by_name,
        };
    return MenuAnchor(
      menuChildren: [
        for (final sort in TaskSort.values)
          MenuItemButton(
            onPressed: () => onChanged(sort),
            child: Text(label(sort), style: AppTypography.bodyMedium()),
          ),
      ],
      builder: (context, controller, _) => AppButton.text(
        label: label(value),
        icon: value == TaskSort.oldest ? 'sort-ascending-fill' : 'sort-descending-fill',
        size: AppButtonSize.small,
        onPressed: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}
