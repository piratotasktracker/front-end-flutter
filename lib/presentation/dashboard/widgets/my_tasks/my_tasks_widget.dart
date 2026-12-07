import 'package:flutter/material.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/my_tasks/my_tasks_cubit.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/dashboard/widgets/my_tasks/my_tasks_table.dart';
import 'package:front_end_flutter_tracker/presentation/reusable_widgets.dart/load_state_builder.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

class MyTasksWidget extends StatelessWidget {
  const MyTasksWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return LoadStateBuilder<MyTasksCubit, List<Task>>(
      builder: (context, tasks) {
        if (tasks.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              AppLocalizations.of(context)!.no_tasks,
              style: AppTypography.bodyMedium(color: DependencyInjectionManager.sl<IAppColorScheme>().mono005),
            ),
          );
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: MyTasksTable(tasks: tasks),
        );
      },
    );
  }
}
