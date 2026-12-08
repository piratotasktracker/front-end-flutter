import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/session/session_cubit.dart';
import 'package:front_end_flutter_tracker/data/data_events.dart';
import 'package:front_end_flutter_tracker/data/project_titles.dart';
import 'package:front_end_flutter_tracker/data/repository/activity/activity_repository.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';
import 'package:front_end_flutter_tracker/data/repository/tasks/task_repository.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/project/project_screen.dart';
import 'package:front_end_flutter_tracker/presentation/tasks/task_form_dialog.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';

import 'fakes.dart';

const bob = User(id: 'u2', email: 'bob@pirato.dev', fullName: 'Bob', roleId: 'r2');
const carol = User(id: 'u3', email: 'carol@pirato.dev', fullName: 'Carol', roleId: 'r2');

late SessionCubit session;

Future<FakeTaskRepository> _setUp() async {
  final sl = DependencyInjectionManager.sl;
  await sl.reset();
  session = await signedInSession();
  final titles = ProjectTitles();
  final events = DataEvents();
  final tasks = FakeTaskRepository(events: events);
  sl
    ..registerSingleton<IAppColorScheme>(LightAppColorsScheme())
    ..registerSingleton(titles)
    ..registerSingleton(events)
    ..registerSingleton<IDashboardRepository>(FakeDashboardRepository(titles: titles)
      ..projects = [
        const Project(id: 'p1', name: 'Alpha', description: '', createdAt: '', updatedAt: '', teamMembers: [bob]),
        const Project(id: 'p2', name: 'Beta', description: '', createdAt: '', updatedAt: '', teamMembers: [carol]),
      ])
    ..registerSingleton<ITaskRepository>(tasks)
    ..registerSingleton<IActivityRepository>(FakeActivityRepository());
  return tasks;
}

/// A page with the given [body] and a button that opens the dialog.
Widget _app({String? projectId, Widget body = const SizedBox()}) => BlocProvider.value(
      value: session,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: Column(
            children: [
              Builder(
                builder: (context) => TextButton(
                  onPressed: () => showTaskFormDialog(context, projectId: projectId),
                  child: const Text('open'),
                ),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1600, 1000);
    view.devicePixelRatio = 1;
  });

  tearDown(() => TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset());

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> pick(WidgetTester tester, String current, String option) async {
    await tester.tap(find.text(current));
    await tester.pumpAndSettle();
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  testWidgets('requires a project and a name', (tester) async {
    final repository = await _setUp();
    await tester.pumpWidget(_app());
    await open(tester);

    await tester.tap(find.text(l10n.create));
    await tester.pumpAndSettle();
    expect(find.text(l10n.select_project), findsNWidgets(2), reason: 'placeholder and error');
    expect(find.text(l10n.cannot_be_empty), findsOneWidget);
    expect(repository.created, isEmpty);
  });

  testWidgets('creates the task in the preselected project with assignee and status', (tester) async {
    final repository = await _setUp();
    await tester.pumpWidget(_app(projectId: 'p1'));
    await open(tester);
    expect(find.text('Alpha'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '  Write docs ');
    await pick(tester, l10n.unassigned, 'Bob');
    await pick(tester, 'New', 'In progress');
    await tester.tap(find.text(l10n.create));
    await tester.pumpAndSettle();

    final request = repository.created.single;
    expect(request.projectId, 'p1');
    expect(request.name, 'Write docs');
    expect(request.assigneeId, 'u2');
    expect(request.status, 'In progress');
    expect(find.text(l10n.new_task), findsNothing);
    expect(find.text(l10n.task_created), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('switching project drops an assignee who is not in it', (tester) async {
    final repository = await _setUp();
    await tester.pumpWidget(_app(projectId: 'p1'));
    await open(tester);
    await pick(tester, l10n.unassigned, 'Bob');
    await pick(tester, 'Alpha', 'Beta');
    expect(find.text('Bob'), findsNothing);
    expect(find.text(l10n.unassigned), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Task');
    await tester.tap(find.text(l10n.create));
    await tester.pumpAndSettle();
    expect(repository.created.single.projectId, 'p2');
    expect(repository.created.single.assigneeId, isNull);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('keeps the dialog open and shows the error when creation fails', (tester) async {
    final repository = await _setUp();
    await tester.pumpWidget(_app(projectId: 'p1'));
    await open(tester);
    repository.error = failure;
    await tester.enterText(find.byType(TextField).first, 'Task');
    await tester.tap(find.text(l10n.create));
    await tester.pumpAndSettle();
    expect(find.text(failure.result), findsOneWidget);
    expect(find.text(l10n.new_task), findsOneWidget);
  });

  testWidgets('the open project page shows the new task without a manual refresh', (tester) async {
    await _setUp();
    await tester.pumpWidget(_app(projectId: 'p1', body: const ProjectScreen(projectId: 'p1')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.no_project_tasks), findsOneWidget);

    await open(tester);
    await tester.enterText(find.byType(TextField).at(1), 'Fresh task');
    await tester.tap(find.text(l10n.create));
    await tester.pumpAndSettle();
    expect(find.text('Fresh task'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });
}
