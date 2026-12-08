import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:front_end_flutter_tracker/data/project_titles.dart';
import 'package:front_end_flutter_tracker/data/task_titles.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/home/widgets/home_side_pane.dart';
import 'package:front_end_flutter_tracker/router.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

typedef BreadCrumb = ({String label, String path});

/// Crumbs for a location: the section, then the open project and task.
List<BreadCrumb> breadCrumbsFor(
  String location,
  AppLocalizations l10n,
  Map<String, String> projectTitles, {
  Map<String, String> taskTitles = const {},
}) {
  final segments = Uri.parse(location).pathSegments;
  final section = AppSection.values.where((s) => s.path == '/${segments.firstOrNull}').firstOrNull;
  if (section == null) {
    return const [];
  }
  return [
    (label: section.label(l10n), path: section.path),
    if (section == AppSection.dashboard && segments.length >= 3 && segments[1] == 'projects')
      (label: projectTitles[segments[2]] ?? l10n.project, path: AppRoutes.project(segments[2])),
    if (section == AppSection.dashboard && segments.length >= 5 && segments[1] == 'projects' && segments[3] == 'tasks')
      (label: taskTitles[segments[4]] ?? l10n.task, path: AppRoutes.task(segments[2], segments[4])),
  ];
}

class BreadCrumbsWidget extends StatelessWidget {
  const BreadCrumbsWidget({required this.location, super.key});

  final String location;

  @override
  Widget build(BuildContext context) {
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    final projectTitles = DependencyInjectionManager.sl<ProjectTitles>();
    final taskTitles = DependencyInjectionManager.sl<TaskTitles>();
    return ListenableBuilder(
      listenable: Listenable.merge([projectTitles, taskTitles]),
      builder: (context, _) {
        final crumbs = breadCrumbsFor(
          location,
          AppLocalizations.of(context)!,
          projectTitles.value,
          taskTitles: taskTitles.value,
        );
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              for (final (index, crumb) in crumbs.indexed) ...[
                if (index > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text('/', style: AppTypography.bodySmall(color: colors.mono005)),
                  ),
                if (index == crumbs.length - 1)
                  Text(crumb.label, style: AppTypography.bodySmall(color: colors.mono001))
                else
                  InkWell(
                    onTap: () => context.go(crumb.path),
                    child: Text(crumb.label, style: AppTypography.bodySmall(color: colors.mono005)),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}
