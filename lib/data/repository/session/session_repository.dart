import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/rest_client.dart';

abstract interface class ISessionRepository {
  Future<ApiResult<User>> getProfile();

  Future<ApiResult<List<Role>>> getRoles();
}

class SessionRepository implements ISessionRepository {
  const SessionRepository({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<ApiResult<User>> getProfile() => guardApi(apiClient.getProfile);

  @override
  Future<ApiResult<List<Role>>> getRoles() => guardApi(apiClient.getRoles);
}
