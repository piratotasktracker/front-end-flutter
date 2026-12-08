import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/comments/comments_cubit.dart';
import 'package:front_end_flutter_tracker/bloc/session/session_cubit.dart';
import 'package:front_end_flutter_tracker/data/repository/comments/comment_repository.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_button.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_dialog.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_text_field.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_toast.dart';
import 'package:front_end_flutter_tracker/presentation/reusable_widgets.dart/error_widget.dart';
import 'package:front_end_flutter_tracker/presentation/reusable_widgets.dart/user_avatar.dart';
import 'package:front_end_flutter_tracker/presentation/tasks/task_table.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

/// Comments of [task], oldest first, with a field to add one. Authors and
/// admins can delete a comment.
class TaskComments extends StatelessWidget {
  const TaskComments({required this.task, super.key});

  final Task task;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CommentsCubit(repository: DependencyInjectionManager.sl<ICommentRepository>(), task: task)..load(),
      child: const _CommentsView(),
    );
  }
}

class _CommentsView extends StatelessWidget {
  const _CommentsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    return BlocConsumer<CommentsCubit, CommentsState>(
      listenWhen: (previous, current) => current.actionError != null && previous.actionError != current.actionError,
      listener: (context, state) => AppToast.show(context, state.actionError!.result, icon: 'prohibit-fill'),
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              state.items.isEmpty ? l10n.comments : '${l10n.comments} (${state.items.length})',
              style: AppTypography.titleMedium(),
            ),
            const SizedBox(height: 12),
            if (state.loading)
              const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()))
            else if (state.loadError case final error?)
              ErrorTextWidget(message: error.result, onRetry: context.read<CommentsCubit>().load)
            else if (state.items.isEmpty)
              Text(l10n.no_comments, style: AppTypography.bodyMedium(color: colors.mono005))
            else
              for (final comment in state.items)
                _CommentTile(comment: comment, deleting: state.deleting.contains(comment.id)),
            const SizedBox(height: 16),
            const _CommentInput(),
          ],
        );
      },
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({required this.comment, required this.deleting});

  final Comment comment;
  final bool deleting;

  Future<void> _delete(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await AppDialog.show<bool>(
      context,
      AppDialog.confirm(
        title: l10n.delete_comment,
        message: l10n.delete_comment_confirm,
        confirmLabel: l10n.delete,
        cancelLabel: l10n.cancel,
        size: AppDialogSize.small,
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<CommentsCubit>().delete(comment);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    final canDelete = context.select<SessionCubit, bool>((session) {
      final state = session.state;
      return (state.role?.isAdmin ?? false) || (comment.author != null && comment.author!.id == state.user?.id);
    });
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Opacity(
        opacity: deleting ? 0.4 : 1,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UserAvatar(user: comment.author, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          comment.author?.fullName ?? l10n.deleted_user,
                          style: AppTypography.titleSmall(),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(formatDateTime(comment.createdAt), style: AppTypography.bodySmall(color: colors.mono005)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  SelectableText(comment.text, style: AppTypography.bodyMedium()),
                ],
              ),
            ),
            if (canDelete)
              AppIconButton(
                icon: 'trash-simple-fill',
                tooltip: l10n.delete_comment,
                onPressed: deleting ? null : () => _delete(context),
              ),
          ],
        ),
      ),
    );
  }
}

class _CommentInput extends StatefulWidget {
  const _CommentInput();

  @override
  State<_CommentInput> createState() => _CommentInputState();
}

class _CommentInputState extends State<_CommentInput> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (await context.read<CommentsCubit>().add(_controller.text) && mounted) {
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sending = context.select<CommentsCubit, bool>((cubit) => cubit.state.sending);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter, meta: true): _send,
        const SingleActivator(LogicalKeyboardKey.enter, control: true): _send,
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          AppTextField(
            controller: _controller,
            placeholder: l10n.write_comment,
            maxLines: 4,
            enabled: !sending,
            keyboardType: TextInputType.multiline,
            inputFormatters: [LengthLimitingTextInputFormatter(CommentRequest.maxLength)],
          ),
          const SizedBox(height: 8),
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => AppButton.filled(
              label: l10n.send,
              icon: 'paper-plane-tilt-fill',
              size: AppButtonSize.small,
              loading: sending,
              onPressed: _controller.text.trim().isEmpty ? null : _send,
            ),
          ),
        ],
      ),
    );
  }
}
