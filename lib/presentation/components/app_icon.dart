import 'package:flutter/widgets.dart';
import 'package:flutter_svg/svg.dart';

/// An icon from `assets/svg`, tinted with [color] or the ambient [IconTheme].
class AppIcon extends StatelessWidget {
  const AppIcon(this.name, {this.size = 16, this.color, super.key});

  /// File name without the extension, e.g. `x-fill`.
  final String name;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? IconTheme.of(context).color;
    return SvgPicture.asset(
      'assets/svg/$name.svg',
      width: size,
      height: size,
      colorFilter: tint == null ? null : ColorFilter.mode(tint, BlendMode.srcIn),
    );
  }
}
