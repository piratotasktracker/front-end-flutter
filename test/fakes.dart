import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/session/session_cubit.dart';
import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/data_events.dart';
import 'package:front_end_flutter_tracker/data/project_titles.dart';
import 'package:front_end_flutter_tracker/data/repository/activity/activity_repository.dart';
import 'package:front_end_flutter_tracker/data/repository/auth/auth_repository_interface.dart';
import 'package:front_end_flutter_tracker/data/repository/comments/comment_repository.dart';
import 'package:front_end_flutter_tracker/data/repository/dashboard/dashboard_repository_interface.dart';
import 'package:front_end_flutter_tracker/data/repository/session/session_repository.dart';
import 'package:front_end_flutter_tracker/data/repository/tasks/task_repository.dart';
import 'package:front_end_flutter_tracker/util/shared_preferences_manager.dart';

const admin = User(id: 'u1', email: 'admin@pirato.dev', fullName: 'Admin', roleId: 'r1');
const adminRole = Role(id: 'r1', name: 'admin', isAdmin: true);
const failure = ApiMessage(result: 'Boom', statusCode: 500);

Project project(String id, {String? name, List<User> teamMembers = const []}) => Project(
    id: id, name: name ?? 'Project $id', description: '', createdAt: '', updatedAt: '', teamMembers: teamMembers);

Activity activity(String id, {String createdAt = '2026-12-07T10:00:00Z'}) => Activity(
      id: id,
      type: ActivityType.taskCreated,
      projectId: 'p1',
      createdAt: createdAt,
      actor: admin,
      details: const {'taskName': 'Task'},
    );

class FakeDashboardRepository implements IDashboardRepository {
  FakeDashboardRepository({this.titles, this.events});

  final ProjectTitles? titles;
  final DataEvents? events;
  List<Project> projects = [project('p1', name: 'Alpha')];
  List<User> users = [admin];
  final created = <ProjectRequest>[];
  final updated = <ProjectRequest>[];
  final deleted = <String>[];
  ApiMessage? error;
  int projectCalls = 0;

  /// When set, getProjects waits for it, so tests can observe in-flight state.
  Completer<void>? gate;

  @override
  Future<ApiResult<List<Project>>> getProjects() async {
    projectCalls++;
    await gate?.future;
    if (error case final error?) {
      return ApiFailure(error);
    }
    titles?.rememberAll(projects);
    return ApiSuccess(projects);
  }

  @override
  Future<ApiResult<Project>> getProject(String id) async {
    await null;
    final found = projects.where((p) => p.id == id).firstOrNull;
    if (found == null) {
      return const ApiFailure(ApiMessage(result: 'Not found', statusCode: 404));
    }
    titles?.rememberAll([found]);
    return ApiSuccess(found);
  }

  @override
  Future<ApiResult<ApiMessage>> createProject(ProjectRequest request) async {
    await null;
    if (error case final error?) {
      return ApiFailure(error);
    }
    created.add(request);
    events?.add(const ProjectsChanged());
    return const ApiSuccess(ApiMessage(result: 'Created', statusCode: 201));
  }

  @override
  Future<ApiResult<ApiMessage>> updateProject(String id, ProjectRequest request) async {
    await null;
    if (error case final error?) {
      return ApiFailure(error);
    }
    updated.add(request);
    projects = [
      for (final p in projects)
        p.id == id
            ? Project(
                id: id,
                name: request.name,
                description: request.description,
                createdAt: p.createdAt,
                updatedAt: p.updatedAt,
                teamMembers: users.where((u) => request.teamMembers.contains(u.id)).toList(),
              )
            : p,
    ];
    events?.add(ProjectsChanged(projectId: id));
    return const ApiSuccess(ApiMessage(result: 'Updated', statusCode: 200));
  }

  @override
  Future<ApiResult<ApiMessage>> deleteProject(String id) async {
    await null;
    if (error case final error?) {
      return ApiFailure(error);
    }
    deleted.add(id);
    projects = projects.where((p) => p.id != id).toList();
    titles?.forget(id);
    events?.add(ProjectsChanged(projectId: id, deleted: true));
    return const ApiSuccess(ApiMessage(result: 'Deleted', statusCode: 200));
  }

  @override
  Future<ApiResult<List<User>>> getUsers() async {
    await null;
    return ApiSuccess(users);
  }
}

Task task(
  String id, {
  String? name,
  String? status,
  String projectId = 'p1',
  String createdAt = '2026-12-07T10:00:00Z',
  User? assignee,
}) =>
    Task(
      id: id,
      name: name ?? 'Task $id',
      description: '',
      status: status,
      projectId: projectId,
      createdById: admin.id,
      assigneeId: assignee?.id,
      createdAt: createdAt,
      updatedAt: createdAt,
      createdBy: admin,
      assignee: assignee,
    );

class FakeTaskRepository implements ITaskRepository {
  FakeTaskRepository({this.events, this.users = const {}});

  final DataEvents? events;

  /// Resolves assignee ids on update.
  final Map<String, User> users;
  List<Task> tasks = [];
  ApiMessage? error;
  final created = <TaskRequest>[];
  final updated = <TaskRequest>[];

  @override
  Future<ApiResult<List<Task>>> getMyTasks() async => const ApiSuccess([]);

  @override
  Future<ApiResult<List<Task>>> getProjectTasks(String projectId) async {
    await null;
    if (error case final error?) {
      return ApiFailure(error);
    }
    return ApiSuccess(tasks.where((t) => t.projectId == projectId).toList());
  }

  @override
  Future<ApiResult<Task>> getTask(String id) async {
    await null;
    if (error case final error?) {
      return ApiFailure(error);
    }
    final found = tasks.where((t) => t.id == id).firstOrNull;
    return found == null ? const ApiFailure(ApiMessage(result: 'Task not found', statusCode: 404)) : ApiSuccess(found);
  }

  @override
  Future<ApiResult<ApiMessage>> updateTask(Task task, TaskRequest request) async {
    await null;
    if (error case final error?) {
      return ApiFailure(error);
    }
    updated.add(request);
    final index = tasks.indexWhere((t) => t.id == task.id);
    tasks[index] = Task(
      id: task.id,
      name: request.name,
      description: request.description,
      status: request.status,
      projectId: request.projectId,
      createdById: task.createdById,
      assigneeId: request.assigneeId,
      createdAt: task.createdAt,
      updatedAt: task.updatedAt,
      createdBy: task.createdBy,
      assignee: request.assigneeId == null ? null : users[request.assigneeId],
      linkedTasks: task.linkedTasks,
    );
    events?.add(TaskUpdated(taskId: task.id, projectId: request.projectId, previousProjectId: task.projectId));
    return const ApiSuccess(ApiMessage(result: 'Updated', statusCode: 200));
  }

  @override
  Future<ApiResult<ApiMessage>> deleteTask(Task task) async {
    await null;
    if (error case final error?) {
      return ApiFailure(error);
    }
    tasks.removeWhere((t) => t.id == task.id);
    events?.add(TaskDeleted(taskId: task.id, projectId: task.projectId));
    return const ApiSuccess(ApiMessage(result: 'Deleted', statusCode: 200));
  }

  @override
  Future<ApiResult<ApiMessage>> createTask(TaskRequest request) async {
    await null;
    if (error case final error?) {
      return ApiFailure(error);
    }
    created.add(request);
    tasks.add(task('t${tasks.length + 1}', name: request.name, status: request.status, projectId: request.projectId));
    events?.add(TaskCreated(projectId: request.projectId));
    return const ApiSuccess(ApiMessage(result: 'Created', statusCode: 200));
  }
}

Comment comment(String id, {String text = 'Looks good', User? author = admin, String taskId = 't1'}) =>
    Comment(id: id, taskId: taskId, text: text, createdAt: '2026-12-07T10:00:00Z', author: author);

class FakeCommentRepository implements ICommentRepository {
  FakeCommentRepository({this.events});

  final DataEvents? events;
  List<Comment> items = [];
  ApiMessage? error;
  final added = <String>[];

  @override
  Future<ApiResult<List<Comment>>> getComments(String taskId) async {
    await null;
    return ApiSuccess(items.where((c) => c.taskId == taskId).toList());
  }

  @override
  Future<ApiResult<Comment>> addComment(Task task, String text) async {
    await null;
    if (error case final error?) {
      return ApiFailure(error);
    }
    added.add(text);
    final created = comment('c${items.length + 1}', text: text, taskId: task.id);
    items.add(created);
    events?.add(CommentsChanged(taskId: task.id, projectId: task.projectId));
    return ApiSuccess(created);
  }

  @override
  Future<ApiResult<ApiMessage>> deleteComment(Task task, Comment comment) async {
    await null;
    if (error case final error?) {
      return ApiFailure(error);
    }
    items.removeWhere((c) => c.id == comment.id);
    events?.add(CommentsChanged(taskId: task.id, projectId: task.projectId));
    return const ApiSuccess(ApiMessage(result: 'Deleted', statusCode: 200));
  }
}

class FakeActivityRepository implements IActivityRepository {
  List<Activity> items = [];
  final requests = <({String? projectId, String? before, int? limit})>[];

  @override
  Future<ApiResult<List<Activity>>> getActivity({String? projectId, String? before, int? limit}) async {
    requests.add((projectId: projectId, before: before, limit: limit));
    final start = before == null ? 0 : items.indexWhere((a) => a.id == before) + 1;
    return ApiSuccess(items.skip(start).take(limit ?? 20).toList());
  }
}

class FakeSessionRepository implements ISessionRepository {
  FakeSessionRepository({this.role = adminRole});

  /// The signed-in user's role; its id must stay `r1`.
  final Role role;
  ApiMessage? error;

  @override
  Future<ApiResult<User>> getProfile() async => error == null ? const ApiSuccess(admin) : ApiFailure(error!);

  @override
  Future<ApiResult<List<Role>>> getRoles() async => ApiSuccess([role]);
}

/// A session signed in as [admin] with [role].
Future<SessionCubit> signedInSession({Role role = adminRole}) async {
  SharedPreferences.setMockInitialValues({'token': 'token'});
  final prefs = SharedPreferencesManager(prefs: await SharedPreferences.getInstance());
  final session = SessionCubit(repository: FakeSessionRepository(role: role), prefs: prefs);
  await session.load();
  return session;
}

class FakeAuthRepository implements IAuthRepository {
  @override
  Future<ApiResult<TokenResponse>> login({required String email, required String password}) async =>
      const ApiSuccess(TokenResponse(token: 'token'));
}
