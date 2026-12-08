import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:front_end_flutter_tracker/bloc/login/login_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/session/session_cubit.dart';
import 'package:front_end_flutter_tracker/data/data_events.dart';
import 'package:front_end_flutter_tracker/data/project_titles.dart';
import 'package:front_end_flutter_tracker/data/task_titles.dart';
import 'package:front_end_flutter_tracker/data/repository/activity/activity_repository.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';
import 'package:front_end_flutter_tracker/data/repository/tasks/task_repository.dart';
import 'package:front_end_flutter_tracker/main.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_button.dart';
import 'package:front_end_flutter_tracker/presentation/dashboard/dashboard_screen.dart';
import 'package:front_end_flutter_tracker/presentation/home/section_placeholder_screen.dart';
import 'package:front_end_flutter_tracker/presentation/login/login_screen.dart';
import 'package:front_end_flutter_tracker/presentation/project/project_screen.dart';
import 'package:front_end_flutter_tracker/router.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/util/shared_preferences_manager.dart';

import 'fakes.dart';

Future<SessionCubit> _setUp({String? token}) async {
  final sl = DependencyInjectionManager.sl;
  await sl.reset();
  SharedPreferences.setMockInitialValues({if (token != null) 'token': token});
  final prefs = SharedPreferencesManager(prefs: await SharedPreferences.getInstance());
  final titles = ProjectTitles();
  final session = SessionCubit(repository: FakeSessionRepository(), prefs: prefs);
  sl
    ..registerSingleton<IAppColorScheme>(LightAppColorsScheme())
    ..registerSingleton(titles)
    ..registerSingleton(DataEvents())
    ..registerSingleton(TaskTitles())
    ..registerSingleton<IDashboardRepository>(FakeDashboardRepository(titles: titles))
    ..registerSingleton<ITaskRepository>(FakeTaskRepository())
    ..registerSingleton<IActivityRepository>(FakeActivityRepository()..items = [activity('1')])
    ..registerSingleton(session)
    ..registerFactory(() => LoginCubit(repository: FakeAuthRepository(), session: session))
    ..registerSingleton(AppRouter.create(session));
  if (token != null) {
    await session.load();
  }
  return session;
}

void main() {
  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1600, 1000);
    view.devicePixelRatio = 1;
  });

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset();
  });

  testWidgets('signed out users land on login and go to the dashboard after signing in', (tester) async {
    await _setUp();
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'admin@pirato.dev');
    await tester.enterText(find.byType(TextField).at(1), 'secret');
    await tester.tap(find.widgetWithText(AppButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('Alpha'), findsWidgets);
  });

  testWidgets('side pane switches sections and project cards open the project', (tester) async {
    await _setUp(token: 'token');
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    final router = DependencyInjectionManager.sl<GoRouter>();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SectionPlaceholderScreen), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/settings');

    await tester.tap(find.text('Dashboard').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alpha'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectScreen), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/dashboard/projects/p1');

    await tester.tap(find.text('Dashboard').first);
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, '/dashboard');
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('signing out returns to login', (tester) async {
    final session = await _setUp(token: 'token');
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    await session.signOut();
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
