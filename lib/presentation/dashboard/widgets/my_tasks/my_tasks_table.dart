import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/project_titles.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/dashboard/widgets/my_tasks/task_data_cell.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

String formatDateTime(String value) {
  final date = DateTime.tryParse(value);
  return date == null ? '' : DateFormat('dd/MM/yyyy, HH:mm').format(date.toLocal());
}

class MyTasksTable extends StatelessWidget {
  const MyTasksTable({required this.tasks, super.key});

  static const rowHeight = 36.0;

  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final headerStyle = AppTypography.titleSmall(
      color: DependencyInjectionManager.sl<IAppColorScheme>().mono001.withValues(alpha: 0.4),
    );
    final columns = <({String label, double width})>[
      (label: l10n.task, width: 440),
      (label: l10n.status, width: 150),
      (label: l10n.project, width: 178),
      (label: l10n.assignee, width: 150),
      (label: l10n.created_by, width: 150),
      (label: l10n.created_at, width: 150),
    ];
    return ValueListenableBuilder(
      valueListenable: DependencyInjectionManager.sl<ProjectTitles>(),
      builder: (context, titles, _) => Theme(
        // DataTable draws row dividers from the divider theme; the design has none.
        data: Theme.of(context).copyWith(dividerTheme: const DividerThemeData(color: Colors.transparent)),
        child: DataTable(
          border: const TableBorder(),
          dataTextStyle: AppTypography.bodyMedium(),
          columnSpacing: 0,
          horizontalMargin: 0,
          dataRowMinHeight: rowHeight,
          dataRowMaxHeight: rowHeight,
          headingRowHeight: rowHeight,
          columns: [
            for (final column in columns)
              DataColumn(label: TaskDataCell(data: column.label, width: column.width, style: headerStyle)),
          ],
          rows: [
            for (final task in tasks)
              DataRow(
                cells: [
                  for (final (i, value) in [
                    task.name,
                    task.status ?? l10n.no_status,
                    titles[task.projectId] ?? task.projectId,
                    task.assignee?.fullName ?? '',
                    task.createdBy.fullName,
                    formatDateTime(task.createdAt),
                  ].indexed)
                    DataCell(TaskDataCell(data: value, width: columns[i].width)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
