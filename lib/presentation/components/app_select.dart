import 'package:flutter/material.dart';

import 'package:front_end_flutter_tracker/presentation/components/app_field_chrome.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_icon.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';

class AppSelectItem<T> {
  const AppSelectItem(this.value, this.label, {this.leading, this.child});

  final T value;

  /// Shown in the field and used for the menu when [child] is not set.
  final String label;
  final Widget? leading;

  /// Custom menu and field content, e.g. a status chip.
  final Widget? child;
}

/// A dropdown that looks like [AppTextField]: label, field with a caret,
/// caption or error. The parent owns [value]; [validator] runs on it inside a
/// [Form].
class AppSelect<T> extends StatefulWidget {
  const AppSelect({
    required this.items,
    required this.value,
    required this.onChanged,
    this.label,
    this.isRequired = false,
    this.placeholder,
    this.caption,
    this.errorText,
    this.validator,
    this.enabled = true,
    super.key,
  });

  final List<AppSelectItem<T>> items;
  final T? value;

  /// Null disables the field, as does [enabled] false.
  final ValueChanged<T>? onChanged;
  final String? label;
  final bool isRequired;
  final String? placeholder;
  final String? caption;
  final String? errorText;
  final FormFieldValidator<T>? validator;
  final bool enabled;

  @override
  State<AppSelect<T>> createState() => _AppSelectState<T>();
}

class _AppSelectState<T> extends State<AppSelect<T>> {
  final _menu = MenuController();
  bool _open = false;

  bool get _enabled => widget.enabled && widget.onChanged != null && widget.items.isNotEmpty;

  void _select(FormFieldState<T> field, T value) {
    widget.onChanged?.call(value);
    // Re-check once the parent has rebuilt with the new value.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (field.mounted && field.hasError) {
        field.validate();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    final selected = widget.items.where((item) => item.value == widget.value).firstOrNull;
    final textStyle = appFieldTextStyle(colors);
    return FormField<T>(
      validator: widget.validator == null ? null : (_) => widget.validator!(widget.value),
      enabled: widget.enabled,
      builder: (field) {
        final error = field.errorText ?? widget.errorText;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.label != null) AppFieldLabel(widget.label!, colors: colors, isRequired: widget.isRequired),
            LayoutBuilder(
              builder: (context, constraints) => MenuAnchor(
                controller: _menu,
                onOpen: () => setState(() => _open = true),
                onClose: () => setState(() => _open = false),
                style: MenuStyle(
                  backgroundColor: WidgetStatePropertyAll(colors.mono0014),
                  surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
                  minimumSize: WidgetStatePropertyAll(Size(constraints.maxWidth, 0)),
                  maximumSize: WidgetStatePropertyAll(Size(constraints.maxWidth, 320)),
                  shape: const WidgetStatePropertyAll(
                    RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
                  ),
                ),
                menuChildren: [
                  for (final item in widget.items)
                    MenuItemButton(
                      // The menu panel sizes to its items, so the items carry the field width.
                      style: MenuItemButton.styleFrom(
                        minimumSize: Size(constraints.maxWidth, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onPressed: () => _select(field, item.value),
                      leadingIcon: item.leading,
                      trailingIcon: item.value == widget.value ? AppIcon('check-fill', color: colors.main001) : null,
                      child: item.child == null
                          ? Text(item.label, style: textStyle)
                          : Align(alignment: AlignmentDirectional.centerStart, widthFactor: 1, child: item.child),
                    ),
                ],
                builder: (context, controller, _) => Semantics(
                  button: true,
                  enabled: _enabled,
                  label: widget.label,
                  value: selected?.label,
                  child: InkWell(
                    borderRadius: const BorderRadius.all(Radius.circular(8)),
                    hoverColor: Colors.transparent,
                    focusColor: Colors.transparent,
                    onTap: _enabled ? () => controller.isOpen ? controller.close() : controller.open() : null,
                    child: InputDecorator(
                      isFocused: _open,
                      isEmpty: selected == null,
                      decoration: appFieldDecoration(
                        colors,
                        hasError: error != null,
                        inactive: !_enabled,
                        hint: widget.placeholder,
                        suffix: Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: AppIcon(_open ? 'caret-up-fill' : 'caret-down-fill', color: colors.mono001),
                        ),
                      ).copyWith(enabled: _enabled),
                      child: SizedBox(
                        height: 20,
                        child: selected == null
                            ? null
                            : Row(
                                children: [
                                  if (selected.leading != null) ...[selected.leading!, const SizedBox(width: 8)],
                                  Flexible(
                                    child: selected.child ??
                                        Text(selected.label, style: textStyle, overflow: TextOverflow.ellipsis),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            AppFieldCaption(colors: colors, caption: widget.caption, error: error),
          ],
        );
      },
    );
  }
}
