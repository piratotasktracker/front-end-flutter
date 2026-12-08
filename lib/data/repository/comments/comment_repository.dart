import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/data_events.dart';
import 'package:front_end_flutter_tracker/data/rest_client.dart';

/// Comments of a task, oldest first. Changes announce [CommentsChanged].
abstract interface class ICommentRepository {
  Future<ApiResult<List<Comment>>> getComments(String taskId);

  Future<ApiResult<Comment>> addComment(Task task, String text);

  Future<ApiResult<ApiMessage>> deleteComment(Task task, Comment comment);
}

class CommentRepository implements ICommentRepository {
  const CommentRepository({required this.apiClient, required this.events});

  final ApiClient apiClient;
  final DataEvents events;

  @override
  Future<ApiResult<List<Comment>>> getComments(String taskId) => guardApi(() => apiClient.getComments(taskId));

  @override
  Future<ApiResult<Comment>> addComment(Task task, String text) => guardApi(() async {
        final comment = await apiClient.addComment(task.id, CommentRequest(text: text));
        events.add(CommentsChanged(taskId: task.id, projectId: task.projectId));
        return comment;
      });

  @override
  Future<ApiResult<ApiMessage>> deleteComment(Task task, Comment comment) => guardApi(() async {
        final message = await apiClient.deleteComment(task.id, comment.id);
        events.add(CommentsChanged(taskId: task.id, projectId: task.projectId));
        return message;
      });
}
