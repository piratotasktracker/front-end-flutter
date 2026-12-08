import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:retrofit/retrofit.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/util/constants.dart';

part 'rest_client.g.dart';

@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio) => _ApiClient(dio);

  @POST(ApiRoutes.login)
  Future<TokenResponse> login(@Body() LoginRequest request);

  @GET(ApiRoutes.me)
  Future<User> getProfile();

  @GET(ApiRoutes.roles)
  Future<List<Role>> getRoles();

  @GET(ApiRoutes.projects)
  Future<List<Project>> getProjects();

  @GET('/projects/{id}')
  Future<Project> getProject(@Path('id') String id);

  @POST(ApiRoutes.projects)
  Future<ApiMessage> createProject(@Body() ProjectRequest request);

  @PUT('/projects/{id}')
  Future<ApiMessage> updateProject(@Path('id') String id, @Body() ProjectRequest request);

  @DELETE('/projects/{id}')
  Future<ApiMessage> deleteProject(@Path('id') String id);

  @GET(ApiRoutes.users)
  Future<List<User>> getUsers();

  @GET(ApiRoutes.myTasks)
  Future<List<Task>> getMyTasks();

  @POST(ApiRoutes.tasks)
  Future<ApiMessage> createTask(@Body() TaskRequest request);

  @GET('/tasks/{id}')
  Future<Task> getTask(@Path('id') String id);

  @PUT('/tasks/{id}')
  Future<ApiMessage> updateTask(@Path('id') String id, @Body() TaskRequest request);

  @DELETE('/tasks/{id}')
  Future<ApiMessage> deleteTask(@Path('id') String id);

  @GET('/tasks/{id}/comments')
  Future<List<Comment>> getComments(@Path('id') String taskId);

  @POST('/tasks/{id}/comments')
  Future<Comment> addComment(@Path('id') String taskId, @Body() CommentRequest request);

  @DELETE('/tasks/{id}/comments/{commentId}')
  Future<ApiMessage> deleteComment(@Path('id') String taskId, @Path('commentId') String commentId);

  @GET('/projects/{id}/tasks/')
  Future<List<Task>> getProjectTasks(@Path('id') String projectId);

  @GET(ApiRoutes.activity)
  Future<List<Activity>> getActivity({
    @Query(ActivityQuery.limit) int? limit,
    @Query(ActivityQuery.before) String? before,
  });

  @GET('/projects/{id}/activity')
  Future<List<Activity>> getProjectActivity(
    @Path('id') String projectId, {
    @Query(ActivityQuery.limit) int? limit,
    @Query(ActivityQuery.before) String? before,
  });
}

abstract final class RestClient {
  /// [token] supplies the current access token; [onUnauthorized] runs when the
  /// backend rejects it, except for the login request itself.
  static ApiClient createClient({
    required String? Function() token,
    required void Function() onUnauthorized,
  }) {
    final dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      receiveDataWhenStatusError: true,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
    ));
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final value = token();
        if (value != null) {
          options.headers['Authorization'] = 'Bearer $value';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401 && error.requestOptions.path != ApiRoutes.login) {
          onUnauthorized();
        }
        handler.next(error);
      },
    ));
    if (kDebugMode) {
      dio.interceptors.add(PrettyDioLogger(requestBody: true, compact: true, maxWidth: 90));
    }
    return ApiClient(dio);
  }
}
