import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/load_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/projects/projects_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/task_form/task_form_cubit.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';
import 'package:front_end_flutter_tracker/data/repository/tasks/task_repository.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_dialog.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_select.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_text_field.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_toast.dart';
import 'package:front_end_flutter_tracker/presentation/reusable_widgets.dart/user_avatar.dart';
import 'package:front_end_flutter_tracker/presentation/tasks/task_status_chip.dart';
import 'package:front_end_flutter_tracker/sl.dart';

/// Opens the task form: "New task" with [projectId] preselected, or "Edit
/// task" for [task]. Shows a toast and returns the saved request on success.
Future<TaskRequest?> showTaskFormDialog(BuildContext context, {String? projectId, Task? task}) async {
  final sl = DependencyInjectionManager.sl;
  final saved = await showDialog<TaskRequest>(
    context: context,
    barrierColor: AppDialog.barrierColor,
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ProjectsCubit(repository: sl<IDashboardRepository>())..load()),
        BlocProvider(create: (_) => TaskFormCubit(repository: sl<ITaskRepository>(), task: task)),
      ],
      child: TaskFormDialog(projectId: task?.projectId ?? projectId, task: task),
    ),
  );
  if (saved != null && context.mounted) {
    final l10n = AppLocalizations.of(context)!;
    AppToast.show(context, task == null ? l10n.task_created : l10n.task_updated);
  }
  return saved;
}

class TaskFormDialog extends StatefulWidget {
  const TaskFormDialog({this.projectId, this.task, super.key});

  final String? projectId;

  /// Edited task; null creates a new one.
  final Task? task;

  @override
  State<TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends State<TaskFormDialog> {
  late final _name = TextEditingController(text: widget.task?.name);
  late final _description = TextEditingController(text: widget.task?.description);
  late String? _projectId = widget.projectId;
  late String? _assigneeId = widget.task?.assigneeId;
  late String _status = widget.task?.status ?? taskStatuses.first;
  TaskRequest? _submitted;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() {
    final request = TaskRequest(
      name: _name.text.trim(),
      description: _description.text.trim(),
      projectId: _projectId!,
      status: _status,
      assigneeId: _assigneeId,
      linkedTasks: [for (final linked in widget.task?.linkedTasks ?? const <TaskSummary>[]) linked.id],
    );
    _submitted = request;
    context.read<TaskFormCubit>().submit(request);
  }

  void _selectProject(String id, List<Project> projects) {
    final members = projects.firstWhere((p) => p.id == id).teamMembers;
    setState(() {
      _projectId = id;
      if (!members.any((member) => member.id == _assigneeId)) {
        _assigneeId = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final editing = widget.task != null;
    final projectsState = context.watch<ProjectsCubit>().state;
    final projects = projectsState is Loaded<List<Project>> ? projectsState.data : const <Project>[];
    final project = projects.where((p) => p.id == _projectId).firstOrNull;
    // Keep a current status the list does not know, e.g. one set elsewhere.
    final statuses = [...taskStatuses, if (!taskStatuses.contains(_status)) _status];
    return BlocConsumer<TaskFormCubit, TaskFormState>(
      listener: (context, state) {
        if (state.status == TaskFormStatus.saved) {
          Navigator.of(context).pop(_submitted);
        }
      },
      builder: (context, state) {
        final editable = state.status == TaskFormStatus.editing;
        return AppDialog.form(
          title: editing ? l10n.edit_task : l10n.new_task,
          size: AppDialogSize.large,
          submitLabel: editing ? l10n.save : l10n.create,
          submitting: !editable,
          errorText:
              state.error?.result ?? (projectsState is LoadFailed<List<Project>> ? projectsState.error.result : null),
          onSubmit: _submit,
          fields: [
            AppSelect<String>(
              label: l10n.project,
              isRequired: true,
              placeholder: l10n.select_project,
              caption: projectsState is Loaded<List<Project>> && projects.isEmpty ? l10n.no_projects_for_task : null,
              value: project?.id,
              enabled: editable,
              items: [for (final p in projects) AppSelectItem(p.id, p.name)],
              onChanged: (id) => _selectProject(id, projects),
              validator: (value) => value == null ? l10n.select_project : null,
            ),
            AppTextField(
              controller: _name,
              label: l10n.task_name,
              isRequired: true,
              autofocus: !editing,
              enabled: editable,
              textInputAction: TextInputAction.next,
              validator: (value) => (value ?? '').trim().isEmpty ? l10n.cannot_be_empty : null,
            ),
            AppTextField(controller: _description, label: l10n.description, enabled: editable, maxLines: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppSelect<String?>(
                    label: l10n.assignee,
                    value: _assigneeId,
                    enabled: editable && project != null,
                    items: assigneeItems(l10n, project?.teamMembers ?? const [], current: widget.task?.assignee),
                    onChanged: (id) => setState(() => _assigneeId = id),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppSelect<String>(
                    label: l10n.status,
                    value: _status,
                    enabled: editable,
                    items: statusItems(statuses),
                    onChanged: (status) => setState(() => _status = status),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// "Unassigned" and the [team]; [current] is kept when it is not in the team.
List<AppSelectItem<String?>> assigneeItems(AppLocalizations l10n, List<User> team, {User? current}) => [
      AppSelectItem(null, l10n.unassigned),
      for (final member in [...team, if (current != null && !team.any((m) => m.id == current.id)) current])
        AppSelectItem(member.id, member.fullName, leading: UserAvatar(user: member, size: 20)),
    ];

List<AppSelectItem<String>> statusItems(List<String> statuses) => [
      for (final status in statuses) AppSelectItem(status, status, child: TaskStatusChip(status: status)),
    ];
