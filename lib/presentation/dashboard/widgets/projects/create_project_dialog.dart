import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:front_end_flutter_tracker/bloc/create_project/create_project_cubit.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_dialog.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_text_field.dart';
import 'package:front_end_flutter_tracker/sl.dart';

/// Returns true once the project is created.
Future<bool> showCreateProjectDialog(BuildContext context, {required String creatorId}) async {
  final created = await showDialog<bool>(
    context: context,
    barrierColor: AppDialog.barrierColor,
    builder: (_) => BlocProvider(
      create: (_) => CreateProjectCubit(
        repository: DependencyInjectionManager.sl<IDashboardRepository>(),
        creatorId: creatorId,
      ),
      child: const CreateProjectDialog(),
    ),
  );
  return created ?? false;
}

class CreateProjectDialog extends StatefulWidget {
  const CreateProjectDialog({super.key});

  @override
  State<CreateProjectDialog> createState() => _CreateProjectDialogState();
}

class _CreateProjectDialogState extends State<CreateProjectDialog> {
  final _name = TextEditingController();
  final _description = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() =>
      context.read<CreateProjectCubit>().submit(name: _name.text.trim(), description: _description.text.trim());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<CreateProjectCubit, CreateProjectState>(
      listener: (context, state) {
        if (state.status == CreateProjectStatus.created) {
          Navigator.of(context).pop(true);
        }
      },
      builder: (context, state) {
        final submitting = state.status != CreateProjectStatus.editing;
        return AppDialog.form(
          title: l10n.create_project,
          submitLabel: l10n.create,
          submitting: submitting,
          errorText: state.error?.result,
          onSubmit: _submit,
          fields: [
            AppTextField(
              controller: _name,
              label: l10n.project_name,
              isRequired: true,
              autofocus: true,
              enabled: !submitting,
              textInputAction: TextInputAction.next,
              validator: (value) => (value ?? '').trim().isEmpty ? l10n.cannot_be_empty : null,
            ),
            AppTextField(
              controller: _description,
              label: l10n.description,
              enabled: !submitting,
              maxLines: 4,
            ),
          ],
        );
      },
    );
  }
}
