import 'package:flutter/material.dart';

import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

/// Statuses offered when creating or editing a task, from the design. The
/// backend accepts any text.
const taskStatuses = ['New', 'Analysis', 'In progress', 'Pending', 'Completed', 'Cancelled'];

/// Status label of a task. The backend stores free text, so known statuses
/// get the design's colors and anything else looks like "New".
class TaskStatusChip extends StatelessWidget {
  const TaskStatusChip({required this.status, super.key});

  final String? status;

  @override
  Widget build(BuildContext context) {
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    final background = switch (status?.trim().toLowerCase()) {
      'analysis' => colors.system005,
      'in progress' || 'in_progress' => colors.main001,
      'completed' || 'done' => colors.system004,
      'cancelled' || 'canceled' => colors.mono006,
      'pending' || 'blocked' => colors.system001,
      _ => null,
    };
    final label = status == null || status!.trim().isEmpty ? AppLocalizations.of(context)!.no_status : status!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: background ?? colors.mono0012,
        borderRadius: const BorderRadius.all(Radius.circular(5)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.bodyMedium(color: background == null ? colors.mono001 : colors.mono0014)
            .copyWith(fontWeight: FontWeight.w400, height: 16 / 14),
      ),
    );
  }
}
