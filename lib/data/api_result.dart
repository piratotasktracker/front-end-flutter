import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

sealed class ApiResult<T> {
  const ApiResult();
}

final class ApiSuccess<T> extends ApiResult<T> {
  const ApiSuccess(this.data);

  final T data;
}

final class ApiFailure<T> extends ApiResult<T> {
  const ApiFailure(this.error);

  final ApiMessage error;
}

/// Runs an API call and turns any failure into the backend's [ApiMessage].
Future<ApiResult<T>> guardApi<T>(Future<T> Function() call) async {
  try {
    return ApiSuccess(await call());
  } on DioException catch (e) {
    return ApiFailure(apiMessageOf(e));
  } catch (_) {
    return const ApiFailure(ApiMessage(result: 'An unexpected error occurred', statusCode: 0));
  }
}

ApiMessage apiMessageOf(DioException e) {
  final data = e.response?.data;
  final body = switch (data) {
    Map() => data,
    String() => _tryDecode(data),
    _ => null,
  };
  final result = body?['result'];
  return ApiMessage(
    result: result is String ? result : 'An error occurred',
    statusCode: e.response?.statusCode ?? 0,
  );
}

Map? _tryDecode(String text) {
  try {
    final decoded = json.decode(text);
    return decoded is Map ? decoded : null;
  } on FormatException {
    return null;
  }
}
