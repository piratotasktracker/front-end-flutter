import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:front_end_flutter_tracker/bloc/login/login_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/session/session_cubit.dart';
import 'package:front_end_flutter_tracker/data/data_events.dart';
import 'package:front_end_flutter_tracker/data/project_titles.dart';
import 'package:front_end_flutter_tracker/data/repository/activity/activity_repository.dart';
import 'package:front_end_flutter_tracker/data/repository/auth/auth_repository.dart';
import 'package:front_end_flutter_tracker/data/repository/auth/auth_repository_interface.dart';
import 'package:front_end_flutter_tracker/data/repository/comments/comment_repository.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';
import 'package:front_end_flutter_tracker/data/repository/session/session_repository.dart';
import 'package:front_end_flutter_tracker/data/repository/tasks/task_repository.dart';
import 'package:front_end_flutter_tracker/data/rest_client.dart';
import 'package:front_end_flutter_tracker/data/task_titles.dart';
import 'package:front_end_flutter_tracker/router.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/util/shared_preferences_manager.dart';

class DependencyInjectionManager {
  static final GetIt sl = GetIt.instance;

  /// App-wide singletons only. Screen cubits are factories created by the
  /// screen's BlocProvider, which also closes them.
  static Future<void> initDependencies(Brightness brightness) async {
    final prefs = SharedPreferencesManager(prefs: await SharedPreferences.getInstance());
    sl.registerSingleton<SharedPreferencesManager>(prefs);

    sl.registerSingleton<IAppColorScheme>(
      brightness == Brightness.light ? LightAppColorsScheme() : DarkAppColorsScheme(),
    );

    sl.registerSingleton<ApiClient>(RestClient.createClient(
      token: prefs.getToken,
      onUnauthorized: () => sl<SessionCubit>().signOut(),
    ));
    sl.registerSingleton<ProjectTitles>(ProjectTitles());
    sl.registerSingleton<DataEvents>(DataEvents());
    sl.registerSingleton<TaskTitles>(TaskTitles());

    sl.registerLazySingleton<IAuthRepository>(() => AuthRepository(apiClient: sl<ApiClient>()));
    sl.registerLazySingleton<ISessionRepository>(() => SessionRepository(apiClient: sl<ApiClient>()));
    sl.registerLazySingleton<IDashboardRepository>(
      () => DashboardRepository(apiClient: sl<ApiClient>(), titles: sl<ProjectTitles>(), events: sl<DataEvents>()),
    );
    sl.registerLazySingleton<ITaskRepository>(
        () => TaskRepository(apiClient: sl<ApiClient>(), events: sl<DataEvents>(), titles: sl<TaskTitles>()));
    sl.registerLazySingleton<ICommentRepository>(
      () => CommentRepository(apiClient: sl<ApiClient>(), events: sl<DataEvents>()),
    );
    sl.registerLazySingleton<IActivityRepository>(() => ActivityRepository(apiClient: sl<ApiClient>()));

    final session = SessionCubit(repository: sl<ISessionRepository>(), prefs: prefs);
    sl.registerSingleton<SessionCubit>(session);
    session.stream.where((state) => !state.hasToken).listen((_) {
      sl<ProjectTitles>().clear();
      sl<TaskTitles>().clear();
    });

    sl.registerFactory<LoginCubit>(() => LoginCubit(repository: sl<IAuthRepository>(), session: session));

    sl.registerSingleton<GoRouter>(AppRouter.create(session));
  }
}
