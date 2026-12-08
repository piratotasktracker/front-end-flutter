import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/activity/activity_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/load_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/project/project_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/session/session_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/task/task_actions_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/task/task_cubit.dart';
import 'package:front_end_flutter_tracker/data/data_events.dart';
import 'package:front_end_flutter_tracker/data/project_titles.dart';
import 'package:front_end_flutter_tracker/data/repository/activity/activity_repository.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';
import 'package:front_end_flutter_tracker/data/repository/tasks/task_repository.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/activity/activity_panel.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_button.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_dialog.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_select.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_toast.dart';
import 'package:front_end_flutter_tracker/presentation/dashboard/dashboard_screen.dart';
import 'package:front_end_flutter_tracker/presentation/reusable_widgets.dart/load_state_builder.dart';
import 'package:front_end_flutter_tracker/presentation/reusable_widgets.dart/user_avatar.dart';
import 'package:front_end_flutter_tracker/presentation/tasks/task_comments.dart';
import 'package:front_end_flutter_tracker/presentation/tasks/task_form_dialog.dart';
import 'package:front_end_flutter_tracker/presentation/tasks/task_request.dart';
import 'package:front_end_flutter_tracker/presentation/tasks/task_status_chip.dart';
import 'package:front_end_flutter_tracker/presentation/tasks/task_table.dart';
import 'package:front_end_flutter_tracker/router.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

/// One task: its properties, description and linked tasks, with the project
/// activity beside it. Status and assignee change in place; editing and
/// deleting follow the role's permissions.
class TaskScreen extends StatelessWidget {
  const TaskScreen({required this.projectId, required this.taskId, super.key});

  /// The project in the route; the task's own project wins once it loads.
  final String projectId;
  final String taskId;

  @override
  Widget build(BuildContext context) {
    final sl = DependencyInjectionManager.sl;
    final events = sl<DataEvents>().stream;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => TaskCubit(
            repository: sl<ITaskRepository>(),
            taskId: taskId,
            reloadOn: events.where((event) => event is TaskUpdated && event.taskId == taskId),
          )..load(),
        ),
        BlocProvider(
          create: (_) => ProjectCubit(repository: sl<IDashboardRepository>(), projectId: projectId)..load(),
        ),
        BlocProvider(
          create: (_) => ActivityCubit(
            repository: sl<IActivityRepository>(),
            projectId: projectId,
            reloadOn: events.where((event) => event.affectsProject(projectId)),
          )..load(),
        ),
        BlocProvider(create: (_) => TaskActionsCubit(repository: sl<ITaskRepository>())),
      ],
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: BlocListener<TaskActionsCubit, TaskActionsState>(
                listener: (context, state) {
                  final l10n = AppLocalizations.of(context)!;
                  if (state.deleted) {
                    AppToast.show(context, l10n.task_deleted, icon: 'trash-simple-fill');
                    context.go(AppRoutes.project(projectId));
                  } else if (state.error case final error?) {
                    AppToast.show(context, error.result, icon: 'prohibit-fill');
                  }
                },
                child: RefreshIndicator(
                  onRefresh: () =>
                      Future.wait([context.read<TaskCubit>().load(), context.read<ActivityCubit>().load()]),
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [LoadStateBuilder<TaskCubit, Task>(builder: (_, task) => _TaskDetails(task))],
                  ),
                ),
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

class _TaskDetails extends StatelessWidget {
  const _TaskDetails(this.task);

  final Task task;

  Future<void> _edit(BuildContext context) async {
    final saved = await showTaskFormDialog(context, task: task);
    if (saved != null && saved.projectId != task.projectId && context.mounted) {
      context.go(AppRoutes.task(saved.projectId, task.id));
    }
  }

  Future<void> _delete(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await AppDialog.show<bool>(
      context,
      AppDialog.confirm(
        title: l10n.delete_task,
        message: l10n.delete_task_confirm(task.name),
        confirmLabel: l10n.delete,
        cancelLabel: l10n.cancel,
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<TaskActionsCubit>().delete(task);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    final session = context.watch<SessionCubit>().state;
    final canUpdate = session.can(Permission.canUpdateTasks);
    final canDelete = session.can(Permission.canDeleteTasks);
    final busy = context.select<TaskActionsCubit, bool>((cubit) => cubit.state.busy);
    final mutedStyle = AppTypography.bodyMedium(color: colors.mono005);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(task.name, style: AppTypography.titleLarge())),
            if (canUpdate) ...[
              const SizedBox(width: 16),
              AppButton.outlined(
                label: l10n.edit,
                icon: 'pencil-simple-fill',
                size: AppButtonSize.small,
                onPressed: busy ? null : () => _edit(context),
              ),
            ],
            if (canDelete) ...[
              const SizedBox(width: 8),
              AppIconButton(
                icon: 'trash-simple-fill',
                tooltip: l10n.delete_task,
                outlined: true,
                onPressed: busy ? null : () => _delete(context),
              ),
            ],
          ],
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 24,
          runSpacing: 16,
          children: [
            _Property(
              label: l10n.status,
              child: canUpdate
                  ? AppSelect<String>(
                      value: task.status,
                      enabled: !busy,
                      items: statusItems(
                          [...taskStatuses, if (task.status case final s? when !taskStatuses.contains(s)) s]),
                      onChanged: (status) {
                        if (status != task.status) {
                          context.read<TaskActionsCubit>().update(task, task.withStatus(status));
                        }
                      },
                    )
                  : Align(alignment: Alignment.centerLeft, child: TaskStatusChip(status: task.status)),
            ),
            _Property(
              label: l10n.assignee,
              child: canUpdate ? _AssigneeSelect(task: task, busy: busy) : _UserLine(task.assignee, l10n.unassigned),
            ),
            _Property(
              label: l10n.project,
              child: ValueListenableBuilder(
                valueListenable: DependencyInjectionManager.sl<ProjectTitles>(),
                builder: (context, titles, _) => Align(
                  alignment: Alignment.centerLeft,
                  child: AppButton.text(
                    label: titles[task.projectId] ?? l10n.project,
                    size: AppButtonSize.small,
                    onPressed: () => context.go(AppRoutes.project(task.projectId)),
                  ),
                ),
              ),
            ),
            _Property(label: l10n.created_by, child: _UserLine(task.createdBy, '')),
            _Property(label: l10n.created_at, child: Text(formatDateTime(task.createdAt), style: mutedStyle)),
            _Property(label: l10n.updated_at, child: Text(formatDateTime(task.updatedAt), style: mutedStyle)),
          ],
        ),
        const SizedBox(height: 32),
        Text(l10n.description, style: AppTypography.titleMedium()),
        const SizedBox(height: 8),
        SelectableText(
          task.description.isEmpty ? l10n.no_description : task.description,
          style: task.description.isEmpty ? mutedStyle : AppTypography.bodyMedium(),
        ),
        if (task.linkedTasks.isNotEmpty) ...[
          const SizedBox(height: 32),
          Text(l10n.linked_tasks, style: AppTypography.titleMedium()),
          const SizedBox(height: 8),
          for (final linked in task.linkedTasks)
            InkWell(
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              onTap: () => context.go(AppRoutes.task(linked.projectId, linked.id)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    TaskStatusChip(status: linked.status),
                    const SizedBox(width: 12),
                    Flexible(child: Text(linked.name, style: AppTypography.bodyMedium())),
                  ],
                ),
              ),
            ),
        ],
        const SizedBox(height: 32),
        TaskComments(key: ValueKey(task.id), task: task),
      ],
    );
  }
}

/// Team of the task's project, loaded by the screen's [ProjectCubit].
class _AssigneeSelect extends StatelessWidget {
  const _AssigneeSelect({required this.task, required this.busy});

  final Task task;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final project = context.watch<ProjectCubit>().state;
    final team = project is Loaded<Project> && project.data.id == task.projectId ? project.data.teamMembers : <User>[];
    return AppSelect<String?>(
      value: task.assigneeId,
      enabled: !busy,
      items: assigneeItems(l10n, team, current: task.assignee),
      onChanged: (id) {
        if (id != task.assigneeId) {
          context.read<TaskActionsCubit>().update(task, task.withAssignee(id));
        }
      },
    );
  }
}

class _Property extends StatelessWidget {
  const _Property({required this.label, required this.child});

  static const width = 240.0;

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: AppTypography.bodyMedium(color: colors.mono008)),
          const SizedBox(height: 8),
          SizedBox(height: 44, child: Align(alignment: Alignment.centerLeft, child: child)),
        ],
      ),
    );
  }
}

class _UserLine extends StatelessWidget {
  const _UserLine(this.user, this.placeholder);

  final User? user;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    final user = this.user;
    if (user == null) {
      return Text(
        placeholder,
        style: AppTypography.bodyMedium(color: DependencyInjectionManager.sl<IAppColorScheme>().mono005),
      );
    }
    return Row(
      children: [
        UserAvatar(user: user, size: 24),
        const SizedBox(width: 8),
        Flexible(child: Text(user.fullName, style: AppTypography.bodyMedium(), overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}
