import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/repository/auth/auth_repository_interface.dart';
import 'package:front_end_flutter_tracker/data/rest_client.dart';

class AuthRepository implements IAuthRepository {
  const AuthRepository({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<ApiResult<TokenResponse>> login({required String email, required String password}) =>
      guardApi(() => apiClient.login(LoginRequest(email: email, password: password)));
}
