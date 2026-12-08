import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/activity/activity_text.dart';
import 'package:front_end_flutter_tracker/presentation/home/widgets/bread_crumbs_widget.dart';
import 'package:front_end_flutter_tracker/router.dart';

import 'fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  group('breadCrumbsFor', () {
    test('shows the section', () {
      expect(breadCrumbsFor('/settings', l10n, const {}).map((c) => c.label), [l10n.settings]);
    });

    test('adds the open project by name', () {
      final crumbs = breadCrumbsFor('/dashboard/projects/p1', l10n, const {'p1': 'Alpha'});
      expect(crumbs.map((c) => c.label), [l10n.dashboard, 'Alpha']);
      expect(crumbs.last.path, '/dashboard/projects/p1');
    });

    test('adds the open task under its project', () {
      final crumbs = breadCrumbsFor(
        '/dashboard/projects/p1/tasks/t1',
        l10n,
        const {'p1': 'Alpha'},
        taskTitles: const {'t1': 'Fix login'},
      );
      expect(crumbs.map((c) => c.label), [l10n.dashboard, 'Alpha', 'Fix login']);
      expect(crumbs.last.path, '/dashboard/projects/p1/tasks/t1');
      expect(breadCrumbsFor('/dashboard/projects/p1/tasks/t2', l10n, const {}).last.label, l10n.task);
    });

    test('falls back while the project name is unknown', () {
      expect(breadCrumbsFor('/dashboard/projects/p2', l10n, const {}).last.label, l10n.project);
    });

    test('is empty outside the sections', () {
      expect(breadCrumbsFor('/login', l10n, const {}), isEmpty);
    });
  });

  test('projectIdOf reads the id of a project page only', () {
    expect(AppRoutes.projectIdOf('/dashboard/projects/p1'), 'p1');
    expect(AppRoutes.projectIdOf('/dashboard'), isNull);
    expect(AppRoutes.projectIdOf('/settings/projects/p1'), isNull);
  });

  group('activityText', () {
    Activity event(ActivityType type, Map<String, dynamic> details, {User? actor = admin}) =>
        Activity(id: '1', type: type, projectId: 'p1', createdAt: '', actor: actor, details: details);

    test('describes assignment and unassignment', () {
      expect(
        activityText(event(ActivityType.taskAssigned, {'taskName': 'Fix', 'to': 'Bob', 'toId': 'u2'}), l10n),
        'Admin assigned Fix to Bob',
      );
      expect(
        activityText(event(ActivityType.taskAssigned, {'taskName': 'Fix', 'to': null, 'toId': null}), l10n),
        'Admin unassigned Fix',
      );
    });

    test('names a deleted actor and a missing status', () {
      final text = activityText(
        event(ActivityType.taskStatusChanged, {'taskName': 'Fix', 'from': null, 'to': 'done'}, actor: null),
        l10n,
      );
      expect(text, contains(l10n.deleted_user));
      expect(text, contains(l10n.no_status));
    });

    test('quotes only comments', () {
      expect(activityQuote(event(ActivityType.commentAdded, {'taskName': 'Fix', 'text': 'LGTM'})), 'LGTM');
      expect(activityQuote(event(ActivityType.taskCreated, {'taskName': 'Fix'})), isNull);
    });
  });
}
