import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/load_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/project_form/project_form_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/session/session_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/users/users_cubit.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_dialog.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_icon.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_select.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_text_field.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_toast.dart';
import 'package:front_end_flutter_tracker/presentation/reusable_widgets.dart/user_avatar.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

/// Opens the project form: a new project, or [project] to edit. Shows a toast
/// and returns whether it was saved.
Future<bool> showProjectFormDialog(BuildContext context, {Project? project}) async {
  final repository = DependencyInjectionManager.sl<IDashboardRepository>();
  final saved = await showDialog<bool>(
    context: context,
    barrierColor: AppDialog.barrierColor,
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => UsersCubit(repository: repository)..load()),
        BlocProvider(create: (_) => ProjectFormCubit(repository: repository, project: project)),
      ],
      child: ProjectFormDialog(project: project),
    ),
  );
  if (saved == true && context.mounted) {
    final l10n = AppLocalizations.of(context)!;
    AppToast.show(context, project == null ? l10n.project_created : l10n.project_updated);
  }
  return saved ?? false;
}

class ProjectFormDialog extends StatefulWidget {
  const ProjectFormDialog({this.project, super.key});

  /// Edited project; null creates a new one.
  final Project? project;

  @override
  State<ProjectFormDialog> createState() => _ProjectFormDialogState();
}

class _ProjectFormDialogState extends State<ProjectFormDialog> {
  late final _name = TextEditingController(text: widget.project?.name);
  late final _description = TextEditingController(text: widget.project?.description);
  late final List<User> _members = [...?widget.project?.teamMembers];

  @override
  void initState() {
    super.initState();
    // A new project starts with its creator, who would not see it otherwise.
    final me = context.read<SessionCubit>().state.user;
    if (widget.project == null && me != null) {
      _members.add(me);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() => context.read<ProjectFormCubit>().submit(ProjectRequest(
        name: _name.text.trim(),
        description: _description.text.trim(),
        teamMembers: [for (final member in _members) member.id],
      ));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final session = context.watch<SessionCubit>().state;
    // Without admin rights, leaving the team would hide the project from you.
    final lockedId = (session.role?.isAdmin ?? false) ? null : session.user?.id;
    final users = switch (context.watch<UsersCubit>().state) {
      Loaded(:final data) => data,
      _ => const <User>[],
    };
    return BlocConsumer<ProjectFormCubit, ProjectFormState>(
      listener: (context, state) {
        if (state.status == ProjectFormStatus.saved) {
          Navigator.of(context).pop(true);
        }
      },
      builder: (context, state) {
        final editable = state.status == ProjectFormStatus.editing;
        final candidates = users.where((user) => !_members.any((member) => member.id == user.id)).toList();
        return AppDialog.form(
          title: widget.project == null ? l10n.create_project : l10n.edit_project,
          submitLabel: widget.project == null ? l10n.create : l10n.save,
          submitting: !editable,
          errorText: state.error?.result,
          onSubmit: _submit,
          fields: [
            AppTextField(
              controller: _name,
              label: l10n.project_name,
              isRequired: true,
              autofocus: widget.project == null,
              enabled: editable,
              textInputAction: TextInputAction.next,
              validator: (value) => (value ?? '').trim().isEmpty ? l10n.cannot_be_empty : null,
            ),
            AppTextField(controller: _description, label: l10n.description, enabled: editable, maxLines: 4),
            Text(l10n.team, style: AppTypography.titleMedium()),
            if (_members.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final member in _members)
                    _MemberChip(
                      user: member,
                      onRemove: !editable || member.id == lockedId
                          ? null
                          : () => setState(() => _members.removeWhere((m) => m.id == member.id)),
                    ),
                ],
              ),
            AppSelect<String>(
              value: null,
              placeholder: l10n.add_member,
              enabled: editable && candidates.isNotEmpty,
              items: [
                for (final user in candidates)
                  AppSelectItem(user.id, user.fullName, leading: UserAvatar(user: user, size: 20)),
              ],
              onChanged: (id) => setState(() => _members.add(users.firstWhere((user) => user.id == id))),
            ),
          ],
        );
      },
    );
  }
}

class _MemberChip extends StatelessWidget {
  const _MemberChip({required this.user, required this.onRemove});

  final User user;

  /// Null keeps the member, e.g. yourself without admin rights.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    return Container(
      padding: EdgeInsets.fromLTRB(4, 4, onRemove == null ? 12 : 4, 4),
      decoration: BoxDecoration(
        color: colors.mono0012,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          UserAvatar(user: user, size: 24),
          const SizedBox(width: 8),
          Text(user.fullName, style: AppTypography.bodyMedium()),
          if (onRemove != null) ...[
            const SizedBox(width: 4),
            Tooltip(
              message: l10n.remove_member,
              child: InkResponse(
                onTap: onRemove,
                radius: 14,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: AppIcon('x-circle-fill', color: colors.mono005),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
