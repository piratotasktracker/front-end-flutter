import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:front_end_flutter_tracker/bloc/create_project/create_project_cubit.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/sl.dart';

/// Returns true once the project is created.
Future<bool> showCreateProjectDialog(BuildContext context, {required String creatorId}) async {
  final created = await showDialog<bool>(
    context: context,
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
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<CreateProjectCubit>().submit(name: _name.text.trim(), description: _description.text.trim());
    }
  }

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
        return AlertDialog(
          title: Text(l10n.create_project),
          content: SizedBox(
            width: 400,
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _name,
                    autofocus: true,
                    enabled: !submitting,
                    decoration: InputDecoration(labelText: l10n.project_name),
                    validator: (value) => (value ?? '').trim().isEmpty ? l10n.cannot_be_empty : null,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _description,
                    enabled: !submitting,
                    decoration: InputDecoration(labelText: l10n.description),
                    maxLines: 3,
                  ),
                  if (state.error case final error?) ...[
                    const SizedBox(height: 16),
                    Text(error.result, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: submitting ? null : () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: submitting ? null : _submit,
              child: submitting
                  ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(l10n.create),
            ),
          ],
        );
      },
    );
  }
}
