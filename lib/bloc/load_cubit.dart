import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';

sealed class LoadState<T> extends Equatable {
  const LoadState();

  @override
  List<Object?> get props => [];
}

final class Loading<T> extends LoadState<T> {
  const Loading();
}

final class Loaded<T> extends LoadState<T> {
  const Loaded(this.data);

  final T data;

  @override
  List<Object?> get props => [data];
}

final class LoadFailed<T> extends LoadState<T> {
  const LoadFailed(this.error);

  final ApiMessage error;

  @override
  List<Object?> get props => [error.statusCode, error.result];
}

/// Loads one resource. A refresh keeps showing the loaded data until the new
/// response arrives, and concurrent calls share one request.
abstract class LoadCubit<T> extends Cubit<LoadState<T>> {
  /// Each event on [reloadOn] triggers a refresh.
  LoadCubit({Stream<Object?>? reloadOn}) : super(Loading<T>()) {
    _reloads = reloadOn?.listen((_) => load());
  }

  Future<void>? _inFlight;
  StreamSubscription<Object?>? _reloads;

  @override
  Future<void> close() async {
    await _reloads?.cancel();
    return super.close();
  }

  Future<ApiResult<T>> fetch();

  Future<void> load() => _inFlight ??= _load().whenComplete(() => _inFlight = null);

  Future<void> _load() async {
    if (state is! Loaded<T>) {
      emit(Loading<T>());
    }
    final result = await fetch();
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      ApiSuccess(:final data) => Loaded<T>(data),
      ApiFailure(:final error) => LoadFailed<T>(error),
    });
  }
}
