import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import 'package:front_end_flutter_tracker/presentation/home/widgets/bread_crumbs_widget.dart';
import 'package:front_end_flutter_tracker/presentation/home/widgets/create_new_task_widget.dart';
import 'package:front_end_flutter_tracker/presentation/home/widgets/profile_widget.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({required this.location, super.key});

  final String location;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      centerTitle: false,
      title: BreadCrumbsWidget(location: location),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(color: DependencyInjectionManager.sl<IAppColorScheme>().mono0010, height: 1),
      ),
      actions: [
        CreateNewTaskWidget(location: location),
        const SizedBox(width: 32),
        for (final icon in ['square-half-fill', 'magnifying-glass-fill', 'bell-ringing-fill'])
          SizedBox.square(
            dimension: 32,
            child: IconButton(onPressed: () {}, icon: SvgPicture.asset('assets/svg/$icon.svg')),
          ),
        const ProfileWidget(),
      ],
    );
  }

  @override
  Size get preferredSize => const Size(double.infinity, 64);
}
