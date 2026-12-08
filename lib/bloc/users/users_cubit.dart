import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/load_cubit.dart';
import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';

class UsersCubit extends LoadCubit<List<User>> {
  UsersCubit({required this.repository});

  final IDashboardRepository repository;

  @override
  Future<ApiResult<List<User>>> fetch() => repository.getUsers();
}
