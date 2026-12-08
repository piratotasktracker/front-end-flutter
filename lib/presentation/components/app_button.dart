import 'package:flutter/material.dart';

import 'package:front_end_flutter_tracker/presentation/components/app_icon.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

enum AppButtonVariant { filled, tonal, outlined, text }

/// Heights from the design: 32 in toolbars, 36 in forms, 40 in dialogs.
enum AppButtonSize {
  small(32, EdgeInsets.symmetric(horizontal: 12, vertical: 6)),
  medium(36, EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
  large(40, EdgeInsets.symmetric(horizontal: 16, vertical: 10));

  const AppButtonSize(this.height, this.padding);

  final double height;
  final EdgeInsets padding;
}

/// The design system button. A null [onPressed] disables it (30% opacity);
/// [loading] keeps its size, shows a spinner and ignores taps.
class AppButton extends StatelessWidget {
  const AppButton.filled({
    required this.label,
    required this.onPressed,
    this.icon,
    this.size = AppButtonSize.medium,
    this.loading = false,
    this.expand = false,
    super.key,
  }) : variant = AppButtonVariant.filled;

  const AppButton.tonal({
    required this.label,
    required this.onPressed,
    this.icon,
    this.size = AppButtonSize.medium,
    this.loading = false,
    this.expand = false,
    super.key,
  }) : variant = AppButtonVariant.tonal;

  const AppButton.outlined({
    required this.label,
    required this.onPressed,
    this.icon,
    this.size = AppButtonSize.medium,
    this.loading = false,
    this.expand = false,
    super.key,
  }) : variant = AppButtonVariant.outlined;

  const AppButton.text({
    required this.label,
    required this.onPressed,
    this.icon,
    this.size = AppButtonSize.medium,
    this.loading = false,
    this.expand = false,
    super.key,
  }) : variant = AppButtonVariant.text;

  final AppButtonVariant variant;
  final String label;
  final VoidCallback? onPressed;

  /// Name of an `assets/svg` icon shown before the label.
  final String? icon;
  final AppButtonSize size;
  final bool loading;

  /// Fills the available width.
  final bool expand;

  bool get enabled => onPressed != null;

  @override
  Widget build(BuildContext context) {
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    final foreground = variant == AppButtonVariant.filled ? colors.mono0014 : colors.main001;
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[AppIcon(icon!, color: foreground), const SizedBox(width: 8)],
        Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
      ],
    );
    final button = TextButton(
      onPressed: loading ? null : onPressed,
      style: appButtonStyle(variant, size, colors),
      child: loading
          ? Stack(
              alignment: Alignment.center,
              children: [
                Visibility.maintain(visible: false, child: content),
                SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
                ),
              ],
            )
          : content,
    );
    return Semantics(
      button: true,
      enabled: enabled && !loading,
      child: Opacity(
        opacity: enabled || loading ? 1 : 0.3,
        child: expand ? SizedBox(width: double.infinity, child: button) : button,
      ),
    );
  }
}

/// A square icon button: 32 px, 16 px icon, borderless unless [outlined].
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.outlined = false,
    this.size = 32,
    this.color,
    super.key,
  });

  final String icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final bool outlined;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    final style = appButtonStyle(
      outlined ? AppButtonVariant.outlined : AppButtonVariant.text,
      AppButtonSize.small,
      colors,
    ).copyWith(
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      minimumSize: WidgetStatePropertyAll(Size.square(size)),
      fixedSize: WidgetStatePropertyAll(Size.square(size)),
    );
    return Opacity(
      opacity: onPressed == null ? 0.3 : 1,
      child: Tooltip(
        message: tooltip,
        child: TextButton(
          onPressed: onPressed,
          style: style,
          child: AppIcon(icon, color: color ?? colors.main001),
        ),
      ),
    );
  }
}

ButtonStyle appButtonStyle(AppButtonVariant variant, AppButtonSize size, IAppColorScheme colors) {
  final filled = variant == AppButtonVariant.filled;
  final foreground = filled ? colors.mono0014 : colors.main001;
  final background = switch (variant) {
    AppButtonVariant.filled => colors.main001,
    AppButtonVariant.tonal => colors.main001.withValues(alpha: 0.04),
    AppButtonVariant.outlined || AppButtonVariant.text => Colors.transparent,
  };
  return ButtonStyle(
    backgroundColor: WidgetStatePropertyAll(background),
    foregroundColor: WidgetStatePropertyAll(foreground),
    overlayColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.pressed)) {
        return foreground.withValues(alpha: 0.16);
      }
      if (states.contains(WidgetState.hovered) || states.contains(WidgetState.focused)) {
        return foreground.withValues(alpha: 0.08);
      }
      return null;
    }),
    side: WidgetStatePropertyAll(
      variant == AppButtonVariant.outlined ? BorderSide(color: colors.main001) : BorderSide.none,
    ),
    shape: const WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8)))),
    padding: WidgetStatePropertyAll(size.padding),
    minimumSize: WidgetStatePropertyAll(Size(0, size.height)),
    maximumSize: WidgetStatePropertyAll(Size(double.infinity, size.height)),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    visualDensity: VisualDensity.standard,
    textStyle: WidgetStatePropertyAll(AppTypography.labelLarge()),
    elevation: const WidgetStatePropertyAll(0),
  );
}
