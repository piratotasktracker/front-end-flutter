import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';

abstract interface class IAuthRepository {
  Future<ApiResult<TokenResponse>> login({required String email, required String password});
}
