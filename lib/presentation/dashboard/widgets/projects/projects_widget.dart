import 'package:flutter/material.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/projects/projects_cubit.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/dashboard/widgets/projects/project_card.dart';
import 'package:front_end_flutter_tracker/presentation/reusable_widgets.dart/load_state_builder.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

class ProjectsWidget extends StatelessWidget {
  const ProjectsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return LoadStateBuilder<ProjectsCubit, List<Project>>(
      builder: (context, projects) {
        if (projects.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              AppLocalizations.of(context)!.no_projects,
              style: AppTypography.bodyMedium(color: DependencyInjectionManager.sl<IAppColorScheme>().mono005),
            ),
          );
        }
        return SizedBox(
          height: ProjectCard.height,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            scrollDirection: Axis.horizontal,
            itemCount: projects.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, i) => ProjectCard(project: projects[i]),
          ),
        );
      },
    );
  }
}
