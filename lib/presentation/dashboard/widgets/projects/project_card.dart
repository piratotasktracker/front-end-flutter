import 'package:flutter/material.dart';

import 'package:avatar_stack/avatar_stack.dart';
import 'package:avatar_stack/positions.dart';
import 'package:go_router/go_router.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/presentation/reusable_widgets.dart/user_avatar.dart';
import 'package:front_end_flutter_tracker/router.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

class ProjectCard extends StatelessWidget {
  const ProjectCard({required this.project, super.key});

  static const height = 168.0;
  static const width = 347.0;

  final Project project;

  @override
  Widget build(BuildContext context) {
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    const radius = BorderRadius.all(Radius.circular(12));
    return SizedBox(
      width: width,
      height: height,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: () => context.go(AppRoutes.project(project.id)),
          child: Ink(
            decoration: BoxDecoration(
              border: Border.all(width: 0.83, color: colors.mono0011),
              borderRadius: radius,
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(project.name, style: AppTypography.titleMedium(), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(
                  project.description,
                  style: AppTypography.bodySmall(color: colors.mono005),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
                if (project.teamMembers.isNotEmpty)
                  SizedBox(
                    height: 36,
                    child: WidgetStack(
                      positions: RestrictedPositions(maxCoverage: 0.7, minCoverage: 0.1, align: StackAlign.left),
                      buildInfoWidget: (surplus) => Center(child: Text('+$surplus', style: AppTypography.bodyMedium())),
                      stackedWidgets: [for (final member in project.teamMembers) UserAvatar(user: member)],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
