import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import 'package:front_end_flutter_tracker/bloc/session/session_cubit.dart';
import 'package:front_end_flutter_tracker/presentation/components/component_gallery.dart';
import 'package:front_end_flutter_tracker/presentation/dashboard/dashboard_screen.dart';
import 'package:front_end_flutter_tracker/presentation/home/home_screen.dart';
import 'package:front_end_flutter_tracker/presentation/home/section_placeholder_screen.dart';
import 'package:front_end_flutter_tracker/presentation/login/login_screen.dart';
import 'package:front_end_flutter_tracker/presentation/project/project_screen.dart';
import 'package:front_end_flutter_tracker/presentation/tasks/task_screen.dart';

/// Sections of the side pane, in display order. Each one is a branch of the
/// shell, so switching sections keeps each section's screen and scroll state.
enum AppSection {
  dashboard('/dashboard', 'assets/svg/squares-four-fill.svg'),
  settings('/settings', 'assets/svg/gear-fine-fill.svg'),
  cicd('/cicd', 'assets/svg/lego-fill.svg'),
  modules('/modules', 'assets/svg/circles-three-fill.svg'),
  documentation('/documentation', 'assets/svg/list-bullets-fill.svg');

  const AppSection(this.path, this.icon);

  final String path;
  final String icon;
}

abstract final class AppRoutes {
  static const login = '/login';
  static const dashboard = '/dashboard';

  /// Debug builds only.
  static const components = '/components';

  static String project(String id) => '$dashboard/projects/$id';

  static String task(String projectId, String taskId) => '${project(projectId)}/tasks/$taskId';

  /// The project id when [location] is a project page.
  static String? projectIdOf(String location) {
    final segments = Uri.parse(location).pathSegments;
    return segments.length >= 3 && '/${segments[0]}' == dashboard && segments[1] == 'projects' ? segments[2] : null;
  }
}

abstract final class AppRouter {
  static GoRouter create(SessionCubit session) => GoRouter(
        initialLocation: AppRoutes.dashboard,
        refreshListenable: _SignedInListenable(session),
        redirect: (context, state) {
          if (state.matchedLocation == AppRoutes.components) {
            return null;
          }
          final atLogin = state.matchedLocation == AppRoutes.login;
          if (!session.state.hasToken) {
            return atLogin ? null : AppRoutes.login;
          }
          return atLogin ? AppRoutes.dashboard : null;
        },
        routes: [
          GoRoute(path: '/', redirect: (_, __) => AppRoutes.dashboard),
          GoRoute(path: '/home', redirect: (_, __) => AppRoutes.dashboard),
          GoRoute(path: AppRoutes.login, builder: (context, state) => const LoginScreen()),
          if (kDebugMode) GoRoute(path: AppRoutes.components, builder: (context, state) => const ComponentGallery()),
          StatefulShellRoute.indexedStack(
            builder: (context, state, shell) => HomeScreen(shell: shell, location: state.uri.path),
            branches: [
              for (final section in AppSection.values)
                StatefulShellBranch(routes: [
                  GoRoute(
                    path: section.path,
                    builder: (context, state) => section == AppSection.dashboard
                        ? const DashboardScreen()
                        : SectionPlaceholderScreen(section: section),
                    routes: [
                      if (section == AppSection.dashboard)
                        GoRoute(
                          path: 'projects/:id',
                          builder: (context, state) {
                            final id = state.pathParameters['id']!;
                            return ProjectScreen(key: ValueKey(id), projectId: id);
                          },
                          routes: [
                            GoRoute(
                              path: 'tasks/:taskId',
                              builder: (context, state) {
                                final id = state.pathParameters['taskId']!;
                                return TaskScreen(
                                    key: ValueKey(id), projectId: state.pathParameters['id']!, taskId: id);
                              },
                            ),
                          ],
                        ),
                    ],
                  ),
                ]),
            ],
          ),
        ],
      );
}

/// Notifies the router only when the user signs in or out, not on every
/// profile reload.
class _SignedInListenable extends ChangeNotifier {
  _SignedInListenable(SessionCubit session) {
    _subscription = session.stream.map((state) => state.hasToken).distinct().listen((_) => notifyListeners());
  }

  late final StreamSubscription<bool> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
