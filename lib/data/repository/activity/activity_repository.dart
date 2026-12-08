import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/rest_client.dart';

abstract interface class IActivityRepository {
  /// Newest first. [projectId] narrows the feed to one project; [before] is
  /// the id of the oldest entry already loaded.
  Future<ApiResult<List<Activity>>> getActivity({String? projectId, String? before, int? limit});
}

class ActivityRepository implements IActivityRepository {
  const ActivityRepository({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<ApiResult<List<Activity>>> getActivity({String? projectId, String? before, int? limit}) => guardApi(
        () => projectId == null
            ? apiClient.getActivity(limit: limit, before: before)
            : apiClient.getProjectActivity(projectId, limit: limit, before: before),
      );
}
