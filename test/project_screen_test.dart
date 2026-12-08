import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/session/session_cubit.dart';
import 'package:front_end_flutter_tracker/data/data_events.dart';
import 'package:front_end_flutter_tracker/data/project_titles.dart';
import 'package:front_end_flutter_tracker/data/repository/activity/activity_repository.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';
import 'package:front_end_flutter_tracker/data/repository/tasks/task_repository.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_text_field.dart';
import 'package:front_end_flutter_tracker/presentation/project/project_screen.dart';
import 'package:front_end_flutter_tracker/presentation/reusable_widgets.dart/user_avatar.dart';
import 'package:front_end_flutter_tracker/presentation/tasks/task_query.dart';
import 'package:front_end_flutter_tracker/presentation/tasks/task_table.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';

import 'fakes.dart';

const bob = User(id: 'u2', email: 'bob@pirato.dev', fullName: 'Bob', roleId: 'r2');

const viewer = Role(id: 'r1', name: 'viewer', permissions: {Permission.canGetTasks, Permission.canGetProjects});

late SessionCubit session;
late FakeDashboardRepository projects;
late ProjectTitles titles;

Future<FakeTaskRepository> _setUp({Role role = adminRole}) async {
  final sl = DependencyInjectionManager.sl;
  await sl.reset();
  session = await signedInSession(role: role);
  titles = ProjectTitles();
  final events = DataEvents();
  final tasks = FakeTaskRepository(events: events);
  projects = FakeDashboardRepository(titles: titles, events: events);
  sl
    ..registerSingleton<IAppColorScheme>(LightAppColorsScheme())
    ..registerSingleton(titles)
    ..registerSingleton(events)
    ..registerSingleton<IDashboardRepository>(projects)
    ..registerSingleton<ITaskRepository>(tasks)
    ..registerSingleton<IActivityRepository>(FakeActivityRepository());
  return tasks;
}

Widget _app() => BlocProvider.value(
      value: session,
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        routerConfig: GoRouter(
          initialLocation: '/dashboard/projects/p1',
          routes: [
            GoRoute(
              path: '/dashboard',
              builder: (_, __) => const Text('dashboard page'),
              routes: [
                GoRoute(
                  path: 'projects/:id',
                  builder: (_, state) => ProjectScreen(projectId: state.pathParameters['id']!),
                ),
              ],
            ),
          ],
        ),
        builder: (context, child) => Scaffold(body: child),
      ),
    );

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  group('queryTasks', () {
    final tasks = [
      task('1', name: 'Write docs', status: 'Done', createdAt: '2026-12-01T10:00:00Z'),
      task('2', name: 'fix login', assignee: bob, createdAt: '2026-12-03T10:00:00Z'),
      task('3', name: 'Add search', status: 'In progress', createdAt: '2026-12-02T10:00:00Z'),
    ];
    List<String> ids(List<Task> list) => [for (final t in list) t.id];

    test('sorts newest first by default, oldest first, or by name', () {
      expect(ids(queryTasks(tasks)), ['2', '3', '1']);
      expect(ids(queryTasks(tasks, sort: TaskSort.oldest)), ['1', '3', '2']);
      expect(ids(queryTasks(tasks, sort: TaskSort.name)), ['3', '2', '1']);
    });

    test('matches name, status and assignee regardless of case', () {
      expect(ids(queryTasks(tasks, query: 'LOGIN')), ['2']);
      expect(ids(queryTasks(tasks, query: 'progress')), ['3']);
      expect(ids(queryTasks(tasks, query: ' bob ')), ['2']);
      expect(queryTasks(tasks, query: 'nothing'), isEmpty);
    });
  });

  group('ProjectScreen', () {
    setUp(() {
      final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
      view.physicalSize = const Size(1600, 1000);
      view.devicePixelRatio = 1;
    });

    tearDown(() => TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset());

    testWidgets('lists the project tasks and filters them by the search', (tester) async {
      final repository = await _setUp();
      repository.tasks = [
        task('1', name: 'Write docs', status: 'Done'),
        task('2', name: 'Fix login', assignee: bob),
        task('3', name: 'Elsewhere', projectId: 'p2'),
      ];
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();

      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Write docs'), findsOneWidget);
      expect(find.text('Fix login'), findsOneWidget);
      expect(find.text('Elsewhere'), findsNothing);
      expect(find.text(l10n.project), findsNothing, reason: 'one project needs no project column');

      await tester.enterText(find.byType(TextField).first, 'login');
      await tester.pumpAndSettle();
      expect(find.text('Write docs'), findsNothing);
      expect(find.text('Fix login'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'zzz');
      await tester.pumpAndSettle();
      expect(find.byType(TaskTable), findsNothing);
      expect(find.text(l10n.no_tasks_found), findsOneWidget);
    });

    testWidgets('sorts by name from the sort menu', (tester) async {
      final repository = await _setUp();
      repository.tasks = [
        task('1', name: 'Beta', createdAt: '2026-12-02T10:00:00Z'),
        task('2', name: 'Alpha task', createdAt: '2026-12-01T10:00:00Z'),
      ];
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('Beta'), lessThan(top('Alpha task')));

      await tester.tap(find.text(l10n.sort_newest));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.sort_by_name).last);
      await tester.pumpAndSettle();
      expect(top('Alpha task'), lessThan(top('Beta')));
    });

    testWidgets('folds members beyond ten into a counter', (tester) async {
      await _setUp();
      (DependencyInjectionManager.sl<IDashboardRepository>() as FakeDashboardRepository).projects = [
        Project(
          id: 'p1',
          name: 'Alpha',
          description: '',
          createdAt: '',
          updatedAt: '',
          teamMembers: [
            for (var i = 0; i < 13; i++) User(id: 'm$i', email: 'm$i@pirato.dev', fullName: 'Member $i', roleId: 'r2'),
          ],
        ),
      ];
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      expect(find.byType(UserAvatar), findsNWidgets(10));
      expect(find.text('+3'), findsOneWidget);
      expect(find.text(l10n.team_members(13)), findsOneWidget);
    });

    testWidgets('shows an empty project and a failed load with retry', (tester) async {
      final repository = await _setUp();
      repository.error = failure;
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      expect(find.text(failure.result), findsOneWidget);

      repository.error = null;
      await tester.tap(find.text(l10n.retry));
      await tester.pumpAndSettle();
      expect(find.text(l10n.no_project_tasks), findsOneWidget);
    });

    testWidgets('edits the project and shows the new name in place', (tester) async {
      await _setUp();
      projects
        ..users = [admin, bob]
        ..projects = [
          project('p1', name: 'Alpha', teamMembers: [admin])
        ];
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.edit));
      await tester.pumpAndSettle();
      expect(find.text(l10n.edit_project), findsOneWidget);
      final name =
          find.descendant(of: find.widgetWithText(AppTextField, l10n.project_name), matching: find.byType(TextField));
      expect(tester.widget<TextField>(name).controller!.text, 'Alpha');

      await tester.enterText(name, 'Alpha 2');
      await tester.tap(find.text(l10n.add_member));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bob').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.save));
      await tester.pumpAndSettle();

      expect(projects.updated.single.name, 'Alpha 2');
      expect(projects.updated.single.teamMembers, [admin.id, bob.id]);
      expect(find.text(l10n.project_updated), findsOneWidget);
      expect(find.text('Alpha 2'), findsOneWidget);
      expect(find.text(l10n.team_members(2)), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('deletes after confirmation and returns to the dashboard', (tester) async {
      await _setUp();
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(l10n.delete_project));
      await tester.pumpAndSettle();
      expect(find.text(l10n.delete_project_confirm('Alpha')), findsOneWidget);
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();
      expect(projects.deleted, isEmpty);

      await tester.tap(find.byTooltip(l10n.delete_project));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.delete));
      await tester.pumpAndSettle();
      expect(projects.deleted, ['p1']);
      expect(titles.value.containsKey('p1'), isFalse);
      expect(find.text('dashboard page'), findsOneWidget);
      expect(find.text(l10n.project_deleted), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('without rights the project has no edit or delete', (tester) async {
      await _setUp(role: viewer);
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text(l10n.edit), findsNothing);
      expect(find.byTooltip(l10n.delete_project), findsNothing);
    });
  });
}
