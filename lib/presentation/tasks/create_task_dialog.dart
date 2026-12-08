import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/create_task/create_task_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/load_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/projects/projects_cubit.dart';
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

/// Opens the "New task" dialog with [projectId] preselected and shows a
/// toast once the task is created. Returns whether it was.
Future<bool> showCreateTaskDialog(BuildContext context, {String? projectId}) async {
  final sl = DependencyInjectionManager.sl;
  final created = await showDialog<bool>(
    context: context,
    barrierColor: AppDialog.barrierColor,
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ProjectsCubit(repository: sl<IDashboardRepository>())..load()),
        BlocProvider(create: (_) => CreateTaskCubit(repository: sl<ITaskRepository>())),
      ],
      child: CreateTaskDialog(projectId: projectId),
    ),
  );
  if (created == true && context.mounted) {
    AppToast.show(context, AppLocalizations.of(context)!.task_created);
  }
  return created ?? false;
}

class CreateTaskDialog extends StatefulWidget {
  const CreateTaskDialog({this.projectId, super.key});

  final String? projectId;

  @override
  State<CreateTaskDialog> createState() => _CreateTaskDialogState();
}

class _CreateTaskDialogState extends State<CreateTaskDialog> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  late String? _projectId = widget.projectId;
  String? _assigneeId;
  String _status = taskStatuses.first;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() => context.read<CreateTaskCubit>().submit(TaskRequest(
        name: _name.text.trim(),
        description: _description.text.trim(),
        projectId: _projectId!,
        status: _status,
        assigneeId: _assigneeId,
      ));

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
    final projectsState = context.watch<ProjectsCubit>().state;
    final projects = projectsState is Loaded<List<Project>> ? projectsState.data : const <Project>[];
    final project = projects.where((p) => p.id == _projectId).firstOrNull;
    return BlocConsumer<CreateTaskCubit, CreateTaskState>(
      listener: (context, state) {
        if (state.status == CreateTaskStatus.created) {
          Navigator.of(context).pop(true);
        }
      },
      builder: (context, state) {
        final submitting = state.status != CreateTaskStatus.editing;
        final editable = !submitting;
        return AppDialog.form(
          title: l10n.new_task,
          size: AppDialogSize.large,
          submitLabel: l10n.create,
          submitting: submitting,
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
              autofocus: true,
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
                    items: [
                      AppSelectItem(null, l10n.unassigned),
                      for (final member in project?.teamMembers ?? const <User>[])
                        AppSelectItem(member.id, member.fullName, leading: UserAvatar(user: member, size: 20)),
                    ],
                    onChanged: (id) => setState(() => _assigneeId = id),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppSelect<String>(
                    label: l10n.status,
                    value: _status,
                    enabled: editable,
                    items: [
                      for (final status in taskStatuses)
                        AppSelectItem(status, status, child: TaskStatusChip(status: status)),
                    ],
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
