import 'package:flutter/material.dart';

import 'package:front_end_flutter_tracker/presentation/components/app_button.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_date_dialog.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_dialog.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_select.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_text_field.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_toast.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

/// Every component in each state, for checking against the design. Served at
/// `/components` in debug builds only.
class ComponentGallery extends StatefulWidget {
  const ComponentGallery({super.key});

  @override
  State<ComponentGallery> createState() => _ComponentGalleryState();
}

class _ComponentGalleryState extends State<ComponentGallery> {
  final _controllers = List.generate(5, (_) => TextEditingController(text: 'Text'));
  DateTime? _date;
  String? _choice;
  String _result = '';

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _show(Object? value) => setState(() => _result = '$value');

  @override
  Widget build(BuildContext context) {
    void noop() {}
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(32),
        children: [
          _Section('Buttons', [
            for (final size in AppButtonSize.values)
              Wrap(spacing: 8, runSpacing: 8, children: [
                AppButton.filled(label: 'Filled ${size.name}', size: size, onPressed: noop),
                AppButton.tonal(label: 'Tonal', size: size, onPressed: noop),
                AppButton.outlined(label: 'Outlined', size: size, onPressed: noop),
                AppButton.text(label: 'Text', size: size, onPressed: noop),
                AppButton.filled(label: 'With icon', icon: 'plus-fill', size: size, onPressed: noop),
              ]),
            Wrap(spacing: 8, runSpacing: 8, children: [
              const AppButton.filled(label: 'Disabled', onPressed: null),
              const AppButton.tonal(label: 'Disabled', onPressed: null),
              const AppButton.outlined(label: 'Disabled', onPressed: null),
              const AppButton.text(label: 'Disabled', onPressed: null),
              AppButton.filled(label: 'Loading', loading: true, onPressed: noop),
              AppButton.outlined(label: 'Loading', loading: true, onPressed: noop),
              AppIconButton(icon: 'dots-three-vertical-fill', tooltip: 'More', onPressed: noop),
              AppIconButton(icon: 'trash-simple-fill', tooltip: 'Delete', outlined: true, onPressed: noop),
              const AppIconButton(icon: 'trash-simple-fill', tooltip: 'Delete', onPressed: null),
            ]),
          ]),
          _Section('Text fields', [
            Wrap(spacing: 24, runSpacing: 24, children: [
              const SizedBox(
                  width: 320,
                  child: AppTextField(label: 'Default', isRequired: true, placeholder: 'Text', caption: 'Caption')),
              SizedBox(
                  width: 320, child: AppTextField(label: 'Filled', controller: _controllers[0], caption: 'Caption')),
              SizedBox(
                  width: 320, child: AppTextField(label: 'Error', controller: _controllers[1], errorText: 'Caption')),
              SizedBox(
                  width: 320,
                  child: AppTextField(
                      label: 'Validated', controller: _controllers[2], validated: true, caption: 'Caption')),
              SizedBox(
                  width: 320,
                  child:
                      AppTextField(label: 'Disabled', controller: _controllers[3], enabled: false, caption: 'Caption')),
              SizedBox(
                  width: 320, child: AppTextField(label: 'Read only', controller: _controllers[4], readOnly: true)),
              const SizedBox(
                  width: 320, child: AppTextField(label: 'Multiline', maxLines: 4, placeholder: 'Description')),
              SizedBox(
                width: 320,
                child: AppDateField(label: 'Date', value: _date, onChanged: (date) => setState(() => _date = date)),
              ),
            ]),
          ]),
          _Section('Selects and toast', [
            Wrap(spacing: 24, runSpacing: 24, children: [
              SizedBox(
                width: 320,
                child: AppSelect<String>(
                  label: 'Select',
                  isRequired: true,
                  placeholder: 'Choose',
                  caption: 'Caption',
                  value: _choice,
                  items: const [AppSelectItem('one', 'One'), AppSelectItem('two', 'Two')],
                  onChanged: (value) => setState(() => _choice = value),
                ),
              ),
              SizedBox(
                width: 320,
                child: AppSelect<String>(
                  label: 'Error',
                  value: null,
                  placeholder: 'Choose',
                  errorText: 'Caption',
                  items: const [AppSelectItem('one', 'One')],
                  onChanged: (_) {},
                ),
              ),
              const SizedBox(
                width: 320,
                child: AppSelect<String>(
                  label: 'Disabled',
                  value: 'one',
                  items: [AppSelectItem('one', 'One')],
                  onChanged: null,
                ),
              ),
            ]),
            AppButton.outlined(
              label: 'Toast',
              onPressed: () => AppToast.show(context, 'Task has been created'),
            ),
          ]),
          _Section('Dialogs', [
            Wrap(spacing: 8, runSpacing: 8, children: [
              AppButton.outlined(
                label: 'Message',
                onPressed: () async => _show(await AppDialog.show(
                  context,
                  const AppDialog.message(title: 'Title', message: 'Some dialogue text!'),
                )),
              ),
              AppButton.outlined(
                label: 'Confirm',
                onPressed: () async => _show(await AppDialog.show<bool>(
                  context,
                  const AppDialog.confirm(title: 'Project deletion', message: 'Do you really want to delete it?'),
                )),
              ),
              AppButton.outlined(
                label: 'Prompt',
                onPressed: () async => _show(await AppDialog.show<String>(
                  context,
                  AppDialog.prompt(
                    title: 'Title',
                    label: 'Label',
                    initialValue: 'Value',
                    validator: (v) => (v ?? '').isEmpty ? 'Required' : null,
                  ),
                )),
              ),
              AppButton.outlined(
                label: 'Large custom',
                onPressed: () => AppDialog.show(
                  context,
                  AppDialog(
                    title: 'New task',
                    size: AppDialogSize.large,
                    actions: [
                      AppButton.filled(label: 'Create', size: AppButtonSize.large, expand: true, onPressed: noop)
                    ],
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('About task', style: AppTypography.titleLarge()),
                        const SizedBox(height: 12),
                        const AppTextField(placeholder: 'Name'),
                        const SizedBox(height: 12),
                        const AppTextField(placeholder: 'Description', maxLines: 8),
                      ],
                    ),
                  ),
                ),
              ),
              AppButton.outlined(
                label: 'Date',
                onPressed: () async => _show(await AppDateDialog.pickDate(context, initialDate: _date)),
              ),
              AppButton.outlined(
                label: 'Period',
                onPressed: () async => _show(await AppDateDialog.pickRange(context)),
              ),
            ]),
            Text('Result: $_result'),
          ]),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.titleLarge()),
          const SizedBox(height: 16),
          for (final child in children) Padding(padding: const EdgeInsets.only(bottom: 16), child: child),
        ],
      ),
    );
  }
}
