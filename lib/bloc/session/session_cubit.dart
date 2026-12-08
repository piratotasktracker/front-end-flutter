import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/repository/session/session_repository.dart';
import 'package:front_end_flutter_tracker/util/shared_preferences_manager.dart';

enum SessionStatus { signedOut, loading, signedIn, failed }

class SessionState extends Equatable {
  const SessionState({required this.status, this.user, this.role, this.error});

  const SessionState.signedOut() : this(status: SessionStatus.signedOut);

  final SessionStatus status;
  final User? user;

  /// Null when the user has no role or it no longer exists.
  final Role? role;
  final ApiMessage? error;

  /// True while a token is stored, even before the profile has loaded.
  bool get hasToken => status != SessionStatus.signedOut;

  bool can(Permission permission) => role?.allows(permission) ?? false;

  @override
  List<Object?> get props => [status, user?.id, role?.id, error?.statusCode, error?.result];
}

/// Who is signed in and what they may do. Lives as long as the app and is
/// reset on sign-out, so no screen keeps the previous user's data.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit({required this.repository, required this.prefs})
      : super(prefs.getToken() == null
            ? const SessionState.signedOut()
            : const SessionState(status: SessionStatus.loading));

  final ISessionRepository repository;
  final SharedPreferencesManager prefs;

  Future<void> signIn(String token) async {
    await prefs.setToken(token);
    emit(const SessionState(status: SessionStatus.loading));
    await load();
  }

  Future<void> load() async {
    if (prefs.getToken() == null) {
      return emit(const SessionState.signedOut());
    }
    if (state.status != SessionStatus.loading) {
      emit(const SessionState(status: SessionStatus.loading));
    }
    final (profile, roles) = await (repository.getProfile(), repository.getRoles()).wait;
    if (isClosed || !state.hasToken) {
      return;
    }
    switch ((profile, roles)) {
      case (ApiSuccess(data: final user), ApiSuccess(data: final roles)):
        emit(SessionState(
          status: SessionStatus.signedIn,
          user: user,
          role: roles.where((role) => role.id == user.roleId).firstOrNull,
        ));
      case (ApiFailure(:final error), _) || (_, ApiFailure(:final error)):
        emit(SessionState(status: SessionStatus.failed, error: error));
    }
  }

  Future<void> signOut() async {
    await prefs.removeToken();
    if (!isClosed && state.status != SessionStatus.signedOut) {
      emit(const SessionState.signedOut());
    }
  }
}
