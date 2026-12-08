import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:front_end_flutter_tracker/presentation/components/app_icon.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

/// Label, a 44 px (or [dense] 32 px) field and a caption, as in the design's text field.
///
/// States: default and filled (grey border), active (focused), error (from
/// [validator] or [errorText]), [validated], disabled ([enabled] false) and
/// [readOnly]. A clear button appears while there is text to clear.
class AppTextField extends StatefulWidget {
  const AppTextField({
    this.controller,
    this.label,
    this.isRequired = false,
    this.placeholder,
    this.caption,
    this.errorText,
    this.validator,
    this.validated = false,
    this.enabled = true,
    this.readOnly = false,
    this.clearable = true,
    this.obscureText = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.suffix,
    this.dense = false,
    super.key,
  });

  /// Defaults to an internal controller.
  final TextEditingController? controller;
  final String? label;

  /// Marks the label with an asterisk; validation stays with [validator].
  final bool isRequired;
  final String? placeholder;
  final String? caption;

  /// Shown instead of the caption and turns the field red.
  final String? errorText;
  final FormFieldValidator<String>? validator;
  final bool validated;
  final bool enabled;
  final bool readOnly;
  final bool clearable;
  final bool obscureText;
  final bool autofocus;
  final int? maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;

  /// Replaces the clear button, e.g. with a calendar or caret icon.
  final Widget? suffix;

  /// 32 px instead of 44, for search and filter fields in toolbars.
  final bool dense;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  TextEditingController? _ownController;

  TextEditingController get _controller => widget.controller ?? (_ownController ??= TextEditingController());

  @override
  void dispose() {
    _ownController?.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    // A read-only field with onTap is a picker and looks like an editable one.
    final picker = widget.readOnly && widget.onTap != null;
    final inactive = !widget.enabled || (widget.readOnly && !picker);
    final textStyle = AppTypography.bodyMedium(color: widget.validated ? colors.system004 : colors.mono001)
        .copyWith(fontWeight: FontWeight.w400, height: 20 / 14);
    final captionStyle = AppTypography.bodyMedium(color: colors.mono008).copyWith(fontWeight: FontWeight.w400);

    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide(color: color, width: width),
        );

    // FormField instead of TextFormField so the caption and the error sit
    // flush with the field, as in the design, rather than under its padding.
    return FormField<String>(
      initialValue: _controller.text,
      validator: widget.validator == null ? null : (_) => widget.validator!(_controller.text),
      enabled: widget.enabled,
      builder: (field) {
        final error = field.errorText ?? widget.errorText;
        final caption = error ?? widget.caption;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.label != null) ...[
              Row(
                children: [
                  Flexible(child: Text(widget.label!, style: captionStyle)),
                  if (widget.isRequired) ...[
                    const SizedBox(width: 2),
                    Semantics(label: '*', child: AppIcon('asterisk-fill', size: 8, color: colors.system001)),
                  ],
                ],
              ),
              const SizedBox(height: 8),
            ],
            ListenableBuilder(
              listenable: _controller,
              builder: (context, _) {
                final showClear =
                    widget.suffix == null && widget.clearable && !inactive && !picker && _controller.text.isNotEmpty;
                return TextField(
                  controller: _controller,
                  enabled: widget.enabled,
                  readOnly: widget.readOnly,
                  obscureText: widget.obscureText,
                  autofocus: widget.autofocus,
                  maxLines: widget.obscureText ? 1 : widget.maxLines,
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  autofillHints: widget.autofillHints,
                  inputFormatters: widget.inputFormatters,
                  onChanged: (value) {
                    field.didChange(value);
                    widget.onChanged?.call(value);
                  },
                  onSubmitted: widget.onSubmitted,
                  onTap: widget.onTap,
                  style: textStyle,
                  // Pins each line to 20 px so the field is 44 px with any font metrics.
                  strutStyle: const StrutStyle(fontSize: 14, height: 20 / 14, forceStrutHeight: true),
                  cursorColor: colors.main002,
                  cursorWidth: 2,
                  cursorRadius: const Radius.circular(2),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: widget.placeholder,
                    hintStyle: textStyle.copyWith(color: colors.mono009),
                    // Marks the error state for the borders; the text is drawn below.
                    error: error == null ? null : const SizedBox.shrink(),
                    contentPadding: widget.dense
                        ? const EdgeInsets.symmetric(horizontal: 12, vertical: 6)
                        : const EdgeInsets.all(12),
                    filled: inactive,
                    fillColor: colors.mono0012,
                    border: border(widget.validated ? colors.system004 : colors.mono009),
                    enabledBorder: border(widget.validated ? colors.system004 : colors.mono009),
                    disabledBorder: border(colors.mono0012),
                    focusedBorder: inactive ? border(colors.mono0012) : border(colors.main002, 1.66),
                    errorBorder: border(colors.system001),
                    focusedErrorBorder: border(colors.system001, 1.66),
                    suffixIconConstraints: const BoxConstraints(minWidth: 32, minHeight: 20),
                    suffixIcon: widget.suffix ??
                        (showClear
                            ? Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: Tooltip(
                                  message: MaterialLocalizations.of(context).deleteButtonTooltip,
                                  child: InkResponse(
                                    onTap: () {
                                      _clear();
                                      field.didChange('');
                                    },
                                    radius: 14,
                                    child: AppIcon(
                                      'x-circle-fill',
                                      size: 20,
                                      color: error != null ? colors.system001 : colors.mono001,
                                    ),
                                  ),
                                ),
                              )
                            : null),
                  ),
                );
              },
            ),
            if (caption != null) ...[
              const SizedBox(height: 8),
              Text(caption, style: error != null ? captionStyle.copyWith(color: colors.system001) : captionStyle),
            ],
          ],
        );
      },
    );
  }
}
