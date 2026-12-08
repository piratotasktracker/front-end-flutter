import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({required this.user, this.size = 36, super.key});

  final User? user;
  final double size;

  @override
  Widget build(BuildContext context) {
    final placeholder = SvgPicture.asset('assets/svg/user-fill.svg', height: size / 2, width: size / 2);
    final avatar = user?.avatar;
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: DependencyInjectionManager.sl<IAppColorScheme>().mono0012,
      child: avatar == null || avatar.isEmpty
          ? placeholder
          : ClipOval(
              child: Image.network(
                avatar,
                fit: BoxFit.cover,
                width: size,
                height: size,
                errorBuilder: (_, __, ___) => placeholder,
              ),
            ),
    );
  }
}
