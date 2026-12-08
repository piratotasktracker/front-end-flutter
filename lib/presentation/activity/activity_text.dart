import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/localization/app_localizations.dart';

/// One line describing [activity]. Names come from the event itself, so the
/// line stays correct after the task or project is renamed or deleted.
String activityText(Activity activity, AppLocalizations l10n) {
  final details = activity.details;
  String? read(String key) => details[key] as String?;
  final actor = activity.actor?.fullName ?? l10n.deleted_user;
  final task = read('taskName') ?? '';
  final project = read('projectName') ?? '';
  return switch (activity.type) {
    ActivityType.taskCreated => l10n.activity_task_created(actor, task),
    ActivityType.taskUpdated => l10n.activity_task_updated(actor, task),
    ActivityType.taskAssigned => switch (read('to')) {
        final assignee? => l10n.activity_task_assigned(actor, task, assignee),
        null when read('toId') != null => l10n.activity_task_assigned(actor, task, l10n.deleted_user),
        null => l10n.activity_task_unassigned(actor, task),
      },
    ActivityType.taskStatusChanged => l10n.activity_task_status(
        actor,
        task,
        read('from') ?? l10n.no_status,
        read('to') ?? l10n.no_status,
      ),
    ActivityType.taskDeleted => l10n.activity_task_deleted(actor, task),
    ActivityType.commentAdded => l10n.activity_comment(actor, task),
    ActivityType.projectCreated => l10n.activity_project_created(actor, project),
    ActivityType.projectUpdated => l10n.activity_project_updated(actor, project),
    ActivityType.projectMemberAdded =>
      l10n.activity_member_added(actor, read('memberName') ?? l10n.deleted_user, project),
    ActivityType.unknown => l10n.activity_unknown(actor),
  };
}

/// The comment text of a `comment_added` event, if any.
String? activityQuote(Activity activity) =>
    activity.type == ActivityType.commentAdded ? activity.details['text'] as String? : null;
