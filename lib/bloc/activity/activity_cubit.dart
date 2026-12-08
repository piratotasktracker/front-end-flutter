import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/repository/activity/activity_repository.dart';

class ActivityState extends Equatable {
  const ActivityState({
    this.items = const [],
    this.loading = true,
    this.loadingMore = false,
    this.hasMore = false,
    this.error,
  });

  final List<Activity> items;

  /// First page in flight with nothing to show yet.
  final bool loading;
  final bool loadingMore;
  final bool hasMore;
  final ApiMessage? error;

  @override
  List<Object?> get props => [items, loading, loadingMore, hasMore, error?.statusCode, error?.result];
}

/// Activity feed, newest first, loaded a page at a time. [projectId] narrows
/// it to one project.
class ActivityCubit extends Cubit<ActivityState> {
  /// Each event on [reloadOn] reloads the newest page.
  ActivityCubit({required this.repository, this.projectId, this.pageSize = 20, Stream<Object?>? reloadOn})
      : super(const ActivityState()) {
    _reloads = reloadOn?.listen((_) => load());
  }

  final IActivityRepository repository;
  final String? projectId;
  final int pageSize;

  Future<void>? _inFlight;
  StreamSubscription<Object?>? _reloads;

  @override
  Future<void> close() async {
    await _reloads?.cancel();
    return super.close();
  }

  /// Loads the newest page, keeping the current items visible meanwhile.
  Future<void> load() => _inFlight ??= _load().whenComplete(() => _inFlight = null);

  Future<void> _load() async {
    emit(ActivityState(items: state.items, loading: state.items.isEmpty, hasMore: state.hasMore));
    final result = await repository.getActivity(projectId: projectId, limit: pageSize);
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      ApiSuccess(:final data) => ActivityState(items: data, loading: false, hasMore: data.length == pageSize),
      ApiFailure(:final error) =>
        ActivityState(items: state.items, loading: false, hasMore: state.hasMore, error: error),
    });
  }

  Future<void> loadMore() async {
    if (_inFlight != null || state.loadingMore || !state.hasMore || state.items.isEmpty) {
      return;
    }
    emit(ActivityState(items: state.items, loading: false, loadingMore: true, hasMore: true));
    final result = await repository.getActivity(projectId: projectId, before: state.items.last.id, limit: pageSize);
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      ApiSuccess(:final data) =>
        ActivityState(items: [...state.items, ...data], loading: false, hasMore: data.length == pageSize),
      ApiFailure(:final error) => ActivityState(items: state.items, loading: false, hasMore: true, error: error),
    });
  }
}
