import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:front_end_flutter_tracker/bloc/activity/activity_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/load_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/projects/projects_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/session/session_cubit.dart';
import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/util/shared_preferences_manager.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'fakes.dart';

class ProjectsReloadingCubit extends LoadCubit<List<Project>> {
  ProjectsReloadingCubit(this.repository, Stream<Object?> events) : super(reloadOn: events);

  final FakeDashboardRepository repository;

  @override
  Future<ApiResult<List<Project>>> fetch() => repository.getProjects();
}

void main() {
  group('LoadCubit', () {
    test('loads data', () async {
      final cubit = ProjectsCubit(repository: FakeDashboardRepository());
      await cubit.load();
      expect(cubit.state, isA<Loaded<List<Project>>>());
      expect((cubit.state as Loaded<List<Project>>).data.single.name, 'Alpha');
    });

    test('reloads on each event of reloadOn and stops after close', () async {
      final repository = FakeDashboardRepository();
      final events = StreamController<Object?>.broadcast();
      final cubit = ProjectsReloadingCubit(repository, events.stream);
      await cubit.load();
      events.add(null);
      await pumpEventQueue();
      expect(repository.projectCalls, 2);
      await cubit.close();
      events.add(null);
      await pumpEventQueue();
      expect(repository.projectCalls, 2);
    });

    test('shares one request between concurrent loads', () async {
      final repository = FakeDashboardRepository()..gate = Completer();
      final cubit = ProjectsCubit(repository: repository);
      final first = cubit.load();
      final second = cubit.load();
      repository.gate!.complete();
      await (first, second).wait;
      expect(repository.projectCalls, 1);
    });

    test('keeps loaded data visible while refreshing', () async {
      final repository = FakeDashboardRepository();
      final cubit = ProjectsCubit(repository: repository);
      await cubit.load();
      repository.gate = Completer();
      final refresh = cubit.load();
      expect(cubit.state, isA<Loaded<List<Project>>>());
      repository.gate!.complete();
      await refresh;
    });

    test('reports failures and recovers on retry', () async {
      final repository = FakeDashboardRepository()..error = failure;
      final cubit = ProjectsCubit(repository: repository);
      await cubit.load();
      expect(cubit.state, isA<LoadFailed<List<Project>>>());
      repository.error = null;
      await cubit.load();
      expect(cubit.state, isA<Loaded<List<Project>>>());
    });

    test('ignores a response that arrives after close', () async {
      final repository = FakeDashboardRepository()..gate = Completer();
      final cubit = ProjectsCubit(repository: repository);
      final load = cubit.load();
      await cubit.close();
      repository.gate!.complete();
      await load;
    });
  });

  group('ActivityCubit', () {
    test('pages with the id of the oldest loaded entry', () async {
      final repository = FakeActivityRepository()..items = [for (var i = 5; i > 0; i--) activity('$i')];
      final cubit = ActivityCubit(repository: repository, projectId: 'p1', pageSize: 2);

      await cubit.load();
      expect(cubit.state.items.map((a) => a.id), ['5', '4']);
      expect(cubit.state.hasMore, isTrue);

      await cubit.loadMore();
      await cubit.loadMore();
      expect(cubit.state.items.map((a) => a.id), ['5', '4', '3', '2', '1']);
      expect(repository.requests.map((r) => r.before), [null, '4', '2']);
      expect(repository.requests.every((r) => r.projectId == 'p1'), isTrue);

      expect(cubit.state.hasMore, isFalse);
      await cubit.loadMore();
      expect(repository.requests, hasLength(3));
    });

    test('a short first page has no more', () async {
      final cubit = ActivityCubit(repository: FakeActivityRepository()..items = [activity('1')]);
      await cubit.load();
      expect(cubit.state.hasMore, isFalse);
      expect(cubit.state.loading, isFalse);
    });
  });

  group('SessionCubit', () {
    late SharedPreferencesManager prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = SharedPreferencesManager(prefs: await SharedPreferences.getInstance());
    });

    test('starts signed out without a token', () {
      expect(SessionCubit(repository: FakeSessionRepository(), prefs: prefs).state.hasToken, isFalse);
    });

    test('signs in, loads the profile and role, then signs out', () async {
      final cubit = SessionCubit(repository: FakeSessionRepository(), prefs: prefs);
      await cubit.signIn('token');
      expect(cubit.state.status, SessionStatus.signedIn);
      expect(cubit.state.user?.id, admin.id);
      expect(cubit.state.can(Permission.canCreateProjects), isTrue);

      await cubit.signOut();
      expect(cubit.state.hasToken, isFalse);
      expect(prefs.getToken(), isNull);
    });

    test('keeps the token when the profile fails to load', () async {
      final cubit = SessionCubit(repository: FakeSessionRepository()..error = failure, prefs: prefs);
      await cubit.signIn('token');
      expect(cubit.state.status, SessionStatus.failed);
      expect(cubit.state.hasToken, isTrue);
      expect(cubit.state.can(Permission.canGetProjects), isFalse);
    });
  });
}
