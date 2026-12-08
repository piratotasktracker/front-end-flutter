import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/data/api_result.dart';
import 'package:front_end_flutter_tracker/data/repository/comments/comment_repository.dart';

class CommentsState extends Equatable {
  const CommentsState({
    this.items = const [],
    this.loading = true,
    this.sending = false,
    this.deleting = const {},
    this.loadError,
    this.actionError,
  });

  /// Oldest first.
  final List<Comment> items;

  /// First load in flight with nothing to show yet.
  final bool loading;
  final bool sending;

  /// Ids of comments being deleted.
  final Set<String> deleting;
  final ApiMessage? loadError;

  /// The last failed add or delete.
  final ApiMessage? actionError;

  CommentsState copyWith({
    List<Comment>? items,
    bool? loading,
    bool? sending,
    Set<String>? deleting,
    ApiMessage? Function()? loadError,
    ApiMessage? Function()? actionError,
  }) =>
      CommentsState(
        items: items ?? this.items,
        loading: loading ?? this.loading,
        sending: sending ?? this.sending,
        deleting: deleting ?? this.deleting,
        loadError: loadError == null ? this.loadError : loadError(),
        actionError: actionError == null ? this.actionError : actionError(),
      );

  @override
  List<Object?> get props => [items, loading, sending, deleting, loadError, actionError];
}

/// Comments of [task]. Added and deleted comments change the list in place,
/// without reloading it.
class CommentsCubit extends Cubit<CommentsState> {
  CommentsCubit({required this.repository, required this.task}) : super(const CommentsState());

  final ICommentRepository repository;
  final Task task;

  Future<void> load() async {
    emit(state.copyWith(loading: state.items.isEmpty, loadError: () => null));
    final result = await repository.getComments(task.id);
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      ApiSuccess(:final data) => state.copyWith(items: data, loading: false),
      ApiFailure(:final error) => state.copyWith(loading: false, loadError: () => error),
    });
  }

  /// Returns whether the comment was added, so the input can be cleared.
  Future<bool> add(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || state.sending) {
      return false;
    }
    emit(state.copyWith(sending: true, actionError: () => null));
    final result = await repository.addComment(task, trimmed);
    if (isClosed) {
      return false;
    }
    switch (result) {
      case ApiSuccess(:final data):
        emit(state.copyWith(items: [...state.items, data], sending: false));
        return true;
      case ApiFailure(:final error):
        emit(state.copyWith(sending: false, actionError: () => error));
        return false;
    }
  }

  Future<void> delete(Comment comment) async {
    if (state.deleting.contains(comment.id)) {
      return;
    }
    emit(state.copyWith(deleting: {...state.deleting, comment.id}, actionError: () => null));
    final result = await repository.deleteComment(task, comment);
    if (isClosed) {
      return;
    }
    final deleting = {...state.deleting}..remove(comment.id);
    emit(switch (result) {
      ApiSuccess() =>
        state.copyWith(items: [...state.items]..removeWhere((c) => c.id == comment.id), deleting: deleting),
      ApiFailure(:final error) => state.copyWith(deleting: deleting, actionError: () => error),
    });
  }
}
