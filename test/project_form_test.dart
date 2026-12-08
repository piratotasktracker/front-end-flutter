import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/session/session_cubit.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_text_field.dart';
import 'package:front_end_flutter_tracker/presentation/projects/project_form_dialog.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';

import 'fakes.dart';

const bob = User(id: 'u2', email: 'bob@pirato.dev', fullName: 'Bob', roleId: 'r2');
const manager = Role(id: 'r1', name: 'manager', permissions: {Permission.canCreateProjects});

late SessionCubit session;
late FakeDashboardRepository projects;

Future<void> _setUp({Role role = adminRole}) async {
  final sl = DependencyInjectionManager.sl;
  await sl.reset();
  session = await signedInSession(role: role);
  projects = FakeDashboardRepository()..users = [admin, bob];
  sl
    ..registerSingleton<IAppColorScheme>(LightAppColorsScheme())
    ..registerSingleton<IDashboardRepository>(projects);
}

Widget _app() => BlocProvider.value(
      value: session,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: Builder(
            builder: (context) =>
                TextButton(onPressed: () => showProjectFormDialog(context), child: const Text('open')),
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
    await tester.pumpWidget(_app());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder field(String label) =>
      find.descendant(of: find.widgetWithText(AppTextField, label), matching: find.byType(TextField));

  testWidgets('a new project starts with the creator, who cannot leave it without admin rights', (tester) async {
    await _setUp(role: manager);
    await open(tester);
    expect(find.text(admin.fullName), findsOneWidget);
    expect(find.byTooltip(l10n.remove_member), findsNothing);

    await tester.tap(find.text(l10n.create));
    await tester.pumpAndSettle();
    expect(find.text(l10n.cannot_be_empty), findsOneWidget);
    expect(projects.created, isEmpty);

    await tester.enterText(field(l10n.project_name), ' Gamma ');
    await tester.tap(find.text(l10n.add_member));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bob').last);
    await tester.pumpAndSettle();
    expect(find.byTooltip(l10n.remove_member), findsOneWidget, reason: 'only Bob can be removed');

    await tester.tap(find.text(l10n.create));
    await tester.pumpAndSettle();
    expect(projects.created.single.name, 'Gamma');
    expect(projects.created.single.teamMembers, [admin.id, bob.id]);
    expect(find.text(l10n.project_created), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('admins can remove themselves; a failed save keeps the dialog open', (tester) async {
    await _setUp();
    await open(tester);
    await tester.tap(find.byTooltip(l10n.remove_member));
    await tester.pumpAndSettle();
    expect(find.text(admin.fullName), findsNothing);

    projects.error = failure;
    await tester.enterText(field(l10n.project_name), 'Gamma');
    await tester.tap(find.text(l10n.create));
    await tester.pumpAndSettle();
    expect(find.text(failure.result), findsOneWidget);
    expect(find.text(l10n.create_project), findsOneWidget);
  });
}
