import 'package:flutter/material.dart';

import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_button.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_icon.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_text_field.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

/// Widths used by the design's dialogs.
enum AppDialogSize {
  small(400),
  medium(500),
  large(640);

  const AppDialogSize(this.width);

  final double width;
}

enum _DialogKind { custom, message, confirm, prompt, form }

/// The one dialog shell of the design: a dark header with the title and a
/// close button, scrollable content and a row of equal-width actions.
/// Named constructors cover the common contents; the default one takes any.
///
/// Show it with [AppDialog.show], which also applies the design's barrier.
class AppDialog extends StatefulWidget {
  /// Any content. [actions] are laid out in equal-width slots.
  const AppDialog({
    required this.title,
    required Widget this.child,
    this.actions = const [],
    this.size = AppDialogSize.medium,
    this.dismissible = true,
    super.key,
  })  : _kind = _DialogKind.custom,
        message = null,
        confirmLabel = null,
        cancelLabel = null,
        fields = const [],
        onSubmit = null,
        submitting = false,
        errorText = null,
        initialValue = null,
        label = null,
        placeholder = null,
        validator = null;

  /// Text and a single button that closes the dialog.
  const AppDialog.message({
    required this.title,
    required String this.message,
    String? buttonLabel,
    this.size = AppDialogSize.small,
    super.key,
  })  : _kind = _DialogKind.message,
        confirmLabel = buttonLabel,
        child = null,
        actions = const [],
        dismissible = true,
        cancelLabel = null,
        fields = const [],
        onSubmit = null,
        submitting = false,
        errorText = null,
        initialValue = null,
        label = null,
        placeholder = null,
        validator = null;

  /// A question; the dialog closes with `true` on confirm and `false` on cancel.
  const AppDialog.confirm({
    required this.title,
    required String this.message,
    this.confirmLabel,
    this.cancelLabel,
    this.size = AppDialogSize.small,
    super.key,
  })  : _kind = _DialogKind.confirm,
        child = null,
        actions = const [],
        dismissible = true,
        fields = const [],
        onSubmit = null,
        submitting = false,
        errorText = null,
        initialValue = null,
        label = null,
        placeholder = null,
        validator = null;

  /// One text field; the dialog closes with the entered text.
  const AppDialog.prompt({
    required this.title,
    this.label,
    this.initialValue,
    this.placeholder,
    this.validator,
    this.confirmLabel,
    this.cancelLabel,
    this.size = AppDialogSize.small,
    super.key,
  })  : _kind = _DialogKind.prompt,
        message = null,
        child = null,
        actions = const [],
        dismissible = true,
        fields = const [],
        onSubmit = null,
        submitting = false,
        errorText = null;

  /// A form of [fields]. [onSubmit] runs once every field validates; the
  /// caller closes the dialog when the work is done. While [submitting] the
  /// dialog cannot be dismissed and the submit button shows progress.
  const AppDialog.form({
    required this.title,
    required this.fields,
    required VoidCallback this.onSubmit,
    String? submitLabel,
    this.cancelLabel,
    this.submitting = false,
    this.errorText,
    this.size = AppDialogSize.medium,
    super.key,
  })  : _kind = _DialogKind.form,
        confirmLabel = submitLabel,
        message = null,
        child = null,
        actions = const [],
        dismissible = !submitting,
        initialValue = null,
        label = null,
        placeholder = null,
        validator = null;

  final _DialogKind _kind;
  final String title;
  final AppDialogSize size;
  final bool dismissible;
  final Widget? child;
  final List<Widget> actions;
  final String? message;
  final String? confirmLabel;
  final String? cancelLabel;
  final List<Widget> fields;
  final VoidCallback? onSubmit;
  final bool submitting;
  final String? errorText;
  final String? initialValue;
  final String? label;
  final String? placeholder;
  final FormFieldValidator<String>? validator;

  /// Semi-transparent black from the design's overlay.
  static const barrierColor = Color(0x29000000);

  static Future<T?> show<T>(BuildContext context, AppDialog dialog) => showDialog<T>(
        context: context,
        barrierColor: barrierColor,
        barrierDismissible: dialog.dismissible,
        builder: (_) => dialog,
      );

  @override
  State<AppDialog> createState() => _AppDialogState();
}

class _AppDialogState extends State<AppDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _prompt = TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _prompt.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    switch (widget._kind) {
      case _DialogKind.prompt:
        Navigator.of(context).pop(_prompt.text.trim());
      case _DialogKind.form:
        widget.onSubmit!();
      default:
        break;
    }
  }

  Widget _body(AppLocalizations l10n, IAppColorScheme colors) {
    final text = AppTypography.bodyMedium(color: colors.mono001).copyWith(fontWeight: FontWeight.w400);
    return switch (widget._kind) {
      _DialogKind.custom => widget.child!,
      _DialogKind.message || _DialogKind.confirm => Text(widget.message!, style: text),
      _DialogKind.prompt => AppTextField(
          controller: _prompt,
          label: widget.label,
          placeholder: widget.placeholder,
          validator: widget.validator,
          autofocus: true,
          onSubmitted: (_) => _submit(),
        ),
      _DialogKind.form => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, field) in widget.fields.indexed) ...[if (i > 0) const SizedBox(height: 12), field],
            if (widget.errorText case final error?) ...[
              const SizedBox(height: 12),
              Text(error, style: text.copyWith(color: colors.system001)),
            ],
          ],
        ),
    };
  }

  List<Widget> _actions(AppLocalizations l10n) {
    final navigator = Navigator.of(context);
    final cancel = AppButton.outlined(
      label: widget.cancelLabel ?? l10n.cancel,
      size: AppButtonSize.large,
      expand: true,
      onPressed: widget.dismissible ? () => navigator.pop(widget._kind == _DialogKind.confirm ? false : null) : null,
    );
    return switch (widget._kind) {
      _DialogKind.custom => widget.actions,
      _DialogKind.message => [
          AppButton.filled(
            label: widget.confirmLabel ?? l10n.ok,
            size: AppButtonSize.large,
            expand: true,
            onPressed: navigator.pop,
          ),
        ],
      _DialogKind.confirm => [
          cancel,
          AppButton.filled(
            label: widget.confirmLabel ?? l10n.yes,
            size: AppButtonSize.large,
            expand: true,
            onPressed: () => navigator.pop(true),
          ),
        ],
      _DialogKind.prompt || _DialogKind.form => [
          cancel,
          AppButton.filled(
            label: widget.confirmLabel ?? l10n.ok,
            size: AppButtonSize.large,
            expand: true,
            loading: widget.submitting,
            onPressed: _submit,
          ),
        ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    final l10n = AppLocalizations.of(context)!;
    final actions = _actions(l10n);
    final body = _body(l10n, colors);
    const radius = BorderRadius.all(Radius.circular(16));
    return PopScope(
      canPop: widget.dismissible,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: widget.size.width),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                borderRadius: radius,
                boxShadow: [BoxShadow(color: Color(0x1F000000), blurRadius: 24, offset: Offset(0, 8))],
              ),
              child: Material(
                color: colors.mono0014,
                borderRadius: radius,
                clipBehavior: Clip.antiAlias,
                child: Semantics(
                  scopesRoute: true,
                  namesRoute: true,
                  explicitChildNodes: true,
                  label: widget.title,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Header(
                          title: widget.title,
                          onClose: widget.dismissible ? () => Navigator.of(context).maybePop() : null,
                        ),
                        Flexible(
                          child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: body),
                        ),
                        if (actions.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: Row(
                              children: [
                                for (final (i, action) in actions.indexed) ...[
                                  if (i > 0) const SizedBox(width: 8),
                                  Expanded(child: action),
                                ],
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.onClose});

  final String title;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    return ColoredBox(
      color: colors.main001,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: AppTypography.labelLarge(color: colors.mono0014)),
              ),
            ),
            const SizedBox(width: 16),
            if (onClose != null)
              Tooltip(
                message: AppLocalizations.of(context)!.close,
                child: InkResponse(
                  onTap: onClose,
                  radius: 16,
                  child: AppIcon('x-fill', size: 20, color: colors.mono0014),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
