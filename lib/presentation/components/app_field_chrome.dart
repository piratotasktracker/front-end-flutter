import 'package:flutter/material.dart';

import 'package:front_end_flutter_tracker/presentation/components/app_icon.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

/// Shared look of the design's input fields: [AppTextField] and [AppSelect].

TextStyle appFieldTextStyle(IAppColorScheme colors, {bool validated = false}) =>
    AppTypography.bodyMedium(color: validated ? colors.system004 : colors.mono001)
        .copyWith(fontWeight: FontWeight.w400, height: 20 / 14);

TextStyle appFieldCaptionStyle(IAppColorScheme colors, {bool error = false}) =>
    AppTypography.bodyMedium(color: error ? colors.system001 : colors.mono008).copyWith(fontWeight: FontWeight.w400);

/// Borders and padding for a 44 px field, or 32 px when [dense]. [inactive]
/// fills it grey (disabled or read-only); [hasError] turns it red.
InputDecoration appFieldDecoration(
  IAppColorScheme colors, {
  bool hasError = false,
  bool validated = false,
  bool inactive = false,
  bool dense = false,
  String? hint,
  Widget? suffix,
}) {
  OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: color, width: width),
      );
  final idle = border(validated ? colors.system004 : colors.mono009);
  return InputDecoration(
    isDense: true,
    hintText: hint,
    hintStyle: appFieldTextStyle(colors).copyWith(color: colors.mono009),
    // Marks the error state for the borders; the text is drawn below the field.
    error: hasError ? const SizedBox.shrink() : null,
    contentPadding: dense ? const EdgeInsets.symmetric(horizontal: 12, vertical: 6) : const EdgeInsets.all(12),
    filled: inactive,
    fillColor: colors.mono0012,
    border: idle,
    enabledBorder: idle,
    disabledBorder: border(colors.mono0012),
    focusedBorder: inactive ? border(colors.mono0012) : border(colors.main002, 1.66),
    errorBorder: border(colors.system001),
    focusedErrorBorder: border(colors.system001, 1.66),
    suffixIconConstraints: const BoxConstraints(minWidth: 32, minHeight: 20),
    suffixIcon: suffix,
  );
}

/// The label above a field, with a red asterisk when [isRequired].
class AppFieldLabel extends StatelessWidget {
  const AppFieldLabel(this.label, {required this.colors, this.isRequired = false, super.key});

  final String label;
  final bool isRequired;
  final IAppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Flexible(child: Text(label, style: appFieldCaptionStyle(colors))),
          if (isRequired) ...[
            const SizedBox(width: 2),
            Semantics(label: '*', child: AppIcon('asterisk-fill', size: 8, color: colors.system001)),
          ],
        ],
      ),
    );
  }
}

/// The caption under a field, or the error in its place.
class AppFieldCaption extends StatelessWidget {
  const AppFieldCaption({required this.colors, this.caption, this.error, super.key});

  final String? caption;
  final String? error;
  final IAppColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final text = error ?? caption;
    if (text == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(text, style: appFieldCaptionStyle(colors, error: error != null)),
    );
  }
}
