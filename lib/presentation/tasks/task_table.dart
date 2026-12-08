import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/project_titles.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/tasks/task_data_cell.dart';
import 'package:front_end_flutter_tracker/presentation/tasks/task_status_chip.dart';
import 'package:front_end_flutter_tracker/router.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

String formatDateTime(String value) {
  final date = DateTime.tryParse(value);
  return date == null ? '' : DateFormat('dd/MM/yyyy, HH:mm').format(date.toLocal());
}

enum _Column { name, status, project, assignee, createdBy, createdAt }

/// Task rows as in the design's tables; [showProject] adds the project column
/// for lists that span projects. A row opens its task.
class TaskTable extends StatelessWidget {
  const TaskTable({required this.tasks, this.showProject = true, super.key});

  static const rowHeight = 36.0;

  final List<Task> tasks;
  final bool showProject;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final headerStyle = AppTypography.titleSmall(
      color: DependencyInjectionManager.sl<IAppColorScheme>().mono001.withValues(alpha: 0.4),
    );
    final columns = <(_Column, String, double)>[
      (_Column.name, l10n.task, 440),
      (_Column.status, l10n.status, 150),
      if (showProject) (_Column.project, l10n.project, 178),
      (_Column.assignee, l10n.assignee, 150),
      (_Column.createdBy, l10n.created_by, 150),
      (_Column.createdAt, l10n.created_at, 150),
    ];
    return ValueListenableBuilder(
      valueListenable: DependencyInjectionManager.sl<ProjectTitles>(),
      builder: (context, titles, _) {
        Widget cell(Task task, _Column column, double width) => switch (column) {
              _Column.status => SizedBox(
                  width: width,
                  child: Align(alignment: Alignment.centerLeft, child: TaskStatusChip(status: task.status)),
                ),
              _ => TaskDataCell(
                  width: width,
                  data: switch (column) {
                    _Column.name => task.name,
                    _Column.project => titles[task.projectId] ?? task.projectId,
                    _Column.assignee => task.assignee?.fullName ?? '',
                    _Column.createdBy => task.createdBy.fullName,
                    _ => formatDateTime(task.createdAt),
                  },
                ),
            };

        return Theme(
          // DataTable draws row dividers from the divider theme; the design has none.
          data: Theme.of(context).copyWith(dividerTheme: const DividerThemeData(color: Colors.transparent)),
          child: DataTable(
            border: const TableBorder(),
            showCheckboxColumn: false,
            dataTextStyle: AppTypography.bodyMedium(),
            columnSpacing: 0,
            horizontalMargin: 0,
            dataRowMinHeight: rowHeight,
            dataRowMaxHeight: rowHeight,
            headingRowHeight: rowHeight,
            columns: [
              for (final (_, label, width) in columns)
                DataColumn(label: TaskDataCell(data: label, width: width, style: headerStyle)),
            ],
            rows: [
              for (final task in tasks)
                DataRow(
                  onSelectChanged: (_) => context.go(AppRoutes.task(task.projectId, task.id)),
                  cells: [for (final (column, _, width) in columns) DataCell(cell(task, column, width))],
                ),
            ],
          ),
        );
      },
    );
  }
}
