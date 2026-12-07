import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/session/session_cubit.dart';
import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/repository/auth/auth_repository_interface.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<ILoginState> {
  LoginCubit({required this.repository, required this.session}) : super(const LoginInitialState());

  final IAuthRepository repository;
  final SessionCubit session;

  Future<void> login({required String email, required String password}) async {
    emit(const LoginLoadingState());
    final result = await repository.login(email: email, password: password);
    if (isClosed) {
      return;
    }
    switch (result) {
      case ApiSuccess(:final data):
        await session.signIn(data.token);
        if (!isClosed) emit(const LoginSuccessState());
      case ApiFailure(:final error):
        emit(LoginErrorState(error: error));
    }
  }
}
