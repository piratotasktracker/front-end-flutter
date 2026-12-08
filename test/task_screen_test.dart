import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/session/session_cubit.dart';
import 'package:front_end_flutter_tracker/data/data_events.dart';
import 'package:front_end_flutter_tracker/data/project_titles.dart';
import 'package:front_end_flutter_tracker/data/repository/activity/activity_repository.dart';
import 'package:front_end_flutter_tracker/data/repository/comments/comment_repository.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';
import 'package:front_end_flutter_tracker/data/repository/tasks/task_repository.dart';
import 'package:front_end_flutter_tracker/data/task_titles.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_button.dart';
import 'package:front_end_flutter_tracker/presentation/project/project_screen.dart';
import 'package:front_end_flutter_tracker/presentation/tasks/task_screen.dart';
import 'package:front_end_flutter_tracker/router.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/util/shared_preferences_manager.dart';

import 'fakes.dart';

const bob = User(id: 'u2', email: 'bob@pirato.dev', fullName: 'Bob', roleId: 'r2');
const viewer = Role(id: 'r1', name: 'viewer', permissions: {Permission.canGetTasks, Permission.canGetProjects});

late FakeTaskRepository tasks;
late FakeCommentRepository comments;

Future<SessionCubit> _setUp({Role role = adminRole}) async {
  final sl = DependencyInjectionManager.sl;
  await sl.reset();
  SharedPreferences.setMockInitialValues({'token': 'token'});
  final prefs = SharedPreferencesManager(prefs: await SharedPreferences.getInstance());
  final session = SessionCubit(repository: FakeSessionRepository(role: role), prefs: prefs);
  await session.load();
  final titles = ProjectTitles();
  final events = DataEvents();
  tasks = FakeTaskRepository(events: events, users: {bob.id: bob})
    ..tasks = [
      task('t1', name: 'Fix login', status: 'New'),
      task('t2', name: 'Write docs', status: 'Done'),
    ];
  sl
    ..registerSingleton<IAppColorScheme>(LightAppColorsScheme())
    ..registerSingleton(titles)
    ..registerSingleton(TaskTitles())
    ..registerSingleton(events)
    ..registerSingleton<IDashboardRepository>(FakeDashboardRepository(titles: titles)
      ..projects = [
        const Project(id: 'p1', name: 'Alpha', description: '', createdAt: '', updatedAt: '', teamMembers: [bob]),
      ])
    ..registerSingleton<ITaskRepository>(tasks)
    ..registerSingleton<ICommentRepository>(comments = FakeCommentRepository(events: events))
    ..registerSingleton<IActivityRepository>(FakeActivityRepository());
  return session;
}

Widget _app(SessionCubit session, String location) {
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: '/dashboard/projects/:id',
        builder: (_, state) => ProjectScreen(projectId: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'tasks/:taskId',
            builder: (_, state) =>
                TaskScreen(projectId: state.pathParameters['id']!, taskId: state.pathParameters['taskId']!),
          ),
        ],
      ),
    ],
  );
  return BlocProvider.value(
    value: session,
    child: MaterialApp.router(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      routerConfig: router,
      builder: (context, child) => Scaffold(body: child),
    ),
  );
}

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1600, 1000);
    view.devicePixelRatio = 1;
  });

  tearDown(() => TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset());

  Future<void> pick(WidgetTester tester, String current, String option) async {
    await tester.tap(find.text(current).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  testWidgets('a task row opens the task page with its properties', (tester) async {
    final session = await _setUp();
    tasks.tasks.first = task('t1', name: 'Fix login', status: 'New', assignee: bob);
    await tester.pumpWidget(_app(session, AppRoutes.project('p1')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fix login'));
    await tester.pumpAndSettle();
    expect(find.byType(TaskScreen), findsOneWidget);
    expect(find.text('Fix login'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text(l10n.no_description), findsOneWidget);
  });

  testWidgets('changes status and assignee in place', (tester) async {
    final session = await _setUp();
    await tester.pumpWidget(_app(session, AppRoutes.task('p1', 't1')));
    await tester.pumpAndSettle();

    await pick(tester, 'New', 'In progress');
    expect(tasks.updated.single.status, 'In progress');
    expect(tasks.updated.single.name, 'Fix login', reason: 'updates send the whole task');
    expect(find.text('In progress'), findsOneWidget);

    await pick(tester, l10n.unassigned, 'Bob');
    expect(tasks.updated.last.assigneeId, 'u2');
    expect(tasks.updated.last.status, 'In progress');
    expect(find.text('Bob'), findsOneWidget);
  });

  testWidgets('edits the task in the form dialog', (tester) async {
    final session = await _setUp();
    await tester.pumpWidget(_app(session, AppRoutes.task('p1', 't1')));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.edit));
    await tester.pumpAndSettle();
    expect(find.text(l10n.edit_task), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Fix login'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Fix login'), 'Fix sign-in');
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();
    expect(tasks.updated.single.name, 'Fix sign-in');
    expect(tasks.updated.single.projectId, 'p1');
    expect(find.text('Fix sign-in'), findsOneWidget);
    expect(find.text(l10n.task_updated), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('deletes after confirmation and returns to the project', (tester) async {
    final session = await _setUp();
    await tester.pumpWidget(_app(session, AppRoutes.task('p1', 't1')));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(l10n.delete_task));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(tasks.tasks, hasLength(2));

    await tester.tap(find.byTooltip(l10n.delete_task));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.delete));
    await tester.pumpAndSettle();
    expect(tasks.tasks.map((t) => t.id), ['t2']);
    expect(find.byType(ProjectScreen), findsOneWidget);
    expect(find.text('Fix login'), findsNothing);
    expect(find.text(l10n.task_deleted), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('without update and delete rights the task is read-only', (tester) async {
    final session = await _setUp(role: viewer);
    await tester.pumpWidget(_app(session, AppRoutes.task('p1', 't1')));
    await tester.pumpAndSettle();
    expect(find.text('Fix login'), findsOneWidget);
    expect(find.text(l10n.edit), findsNothing);
    expect(find.byTooltip(l10n.delete_task), findsNothing);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();
    expect(find.text('In progress'), findsNothing, reason: 'the status is a chip, not a menu');
  });

  group('comments', () {
    testWidgets('lists comments and adds one', (tester) async {
      final session = await _setUp();
      comments.items = [comment('c1', text: 'First!', author: bob)];
      await tester.pumpWidget(_app(session, AppRoutes.task('p1', 't1')));
      await tester.pumpAndSettle();
      expect(find.text('${l10n.comments} (1)'), findsOneWidget);
      expect(find.text('First!'), findsOneWidget);

      final send = find.widgetWithText(AppButton, l10n.send);
      expect(tester.widget<AppButton>(send).onPressed, isNull, reason: 'nothing to send yet');
      await tester.enterText(find.widgetWithText(TextField, l10n.write_comment), '  On it  ');
      await tester.pump();
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(comments.added, ['On it']);
      expect(find.text('On it'), findsOneWidget);
      expect(find.text('${l10n.comments} (2)'), findsOneWidget);
      expect(find.widgetWithText(TextField, l10n.write_comment), findsOneWidget, reason: 'the input is cleared');
    });

    testWidgets('keeps the text when adding fails', (tester) async {
      final session = await _setUp();
      await tester.pumpWidget(_app(session, AppRoutes.task('p1', 't1')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.no_comments), findsOneWidget);

      comments.error = failure;
      await tester.enterText(find.widgetWithText(TextField, l10n.write_comment), 'Hello');
      await tester.pump();
      await tester.tap(find.widgetWithText(AppButton, l10n.send));
      await tester.pumpAndSettle();
      expect(find.text(failure.result), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Hello'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('admins delete any comment after confirmation', (tester) async {
      final session = await _setUp();
      comments.items = [comment('c1', text: 'Remove me', author: bob)];
      await tester.pumpWidget(_app(session, AppRoutes.task('p1', 't1')));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(l10n.delete_comment));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.delete));
      await tester.pumpAndSettle();
      expect(comments.items, isEmpty);
      expect(find.text('Remove me'), findsNothing);
      expect(find.text(l10n.no_comments), findsOneWidget);
    });

    testWidgets('other users delete only their own comments', (tester) async {
      final session = await _setUp(role: viewer);
      comments.items = [comment('c1', text: 'Mine'), comment('c2', text: 'Not mine', author: bob)];
      await tester.pumpWidget(_app(session, AppRoutes.task('p1', 't1')));
      await tester.pumpAndSettle();
      expect(find.byTooltip(l10n.delete_comment), findsOneWidget);
      final tile = find.ancestor(of: find.text('Mine'), matching: find.byType(Row)).first;
      expect(find.descendant(of: tile, matching: find.byTooltip(l10n.delete_comment)), findsOneWidget);
    });
  });

  testWidgets('an unknown task shows the error', (tester) async {
    final session = await _setUp();
    await tester.pumpWidget(_app(session, AppRoutes.task('p1', 'missing')));
    await tester.pumpAndSettle();
    expect(find.text('Task not found'), findsOneWidget);
  });
}
