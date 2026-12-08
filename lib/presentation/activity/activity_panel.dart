import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:task_tracker_shared/task_tracker_shared.dart';

import 'package:front_end_flutter_tracker/bloc/activity/activity_cubit.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/activity/activity_text.dart';
import 'package:front_end_flutter_tracker/presentation/reusable_widgets.dart/error_widget.dart';
import 'package:front_end_flutter_tracker/presentation/reusable_widgets.dart/user_avatar.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

/// The activity feed of the [ActivityCubit] above it, grouped by day. Scrolling
/// near the end loads the next page.
class ActivityPanel extends StatefulWidget {
  const ActivityPanel({super.key});

  static const width = 345.0;

  @override
  State<ActivityPanel> createState() => _ActivityPanelState();
}

class _ActivityPanelState extends State<ActivityPanel> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.extentAfter < 300) {
      context.read<ActivityCubit>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    final l10n = AppLocalizations.of(context)!;
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(left: BorderSide(color: colors.mono0010))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.activity, style: AppTypography.titleLarge()),
          ),
          Expanded(
            child: BlocBuilder<ActivityCubit, ActivityState>(
              builder: (context, state) {
                if (state.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.items.isEmpty) {
                  return state.error != null
                      ? ErrorTextWidget(message: state.error!.result, onRetry: context.read<ActivityCubit>().load)
                      : Center(
                          child: Text(l10n.no_activity, style: AppTypography.bodyMedium(color: colors.mono005)),
                        );
                }
                final entries = _entries(state.items);
                final footer = state.loadingMore || state.error != null;
                return ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  itemCount: entries.length + (footer ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (i == entries.length) {
                      return state.loadingMore
                          ? const Padding(
                              padding: EdgeInsets.all(16),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          : ErrorTextWidget(
                              message: state.error!.result,
                              onRetry: context.read<ActivityCubit>().loadMore,
                            );
                    }
                    return switch (entries[i]) {
                      final String day => Padding(
                          padding: EdgeInsets.only(top: i == 0 ? 0 : 16, bottom: 8),
                          child: Text(day, style: AppTypography.labelMedium(color: colors.mono005)),
                        ),
                      final Activity activity => ActivityTile(activity: activity),
                      _ => const SizedBox.shrink(),
                    };
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Day headers interleaved with the activities of that day.
  static List<Object> _entries(List<Activity> items) {
    final format = DateFormat('dd/MM/yyyy');
    final entries = <Object>[];
    String? day;
    for (final activity in items) {
      final date = DateTime.tryParse(activity.createdAt)?.toLocal();
      final label = date == null ? '' : format.format(date);
      if (label != day) {
        entries.add(day = label);
      }
      entries.add(activity);
    }
    return entries;
  }
}

class ActivityTile extends StatelessWidget {
  const ActivityTile({required this.activity, super.key});

  final Activity activity;

  @override
  Widget build(BuildContext context) {
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    final date = DateTime.tryParse(activity.createdAt)?.toLocal();
    final quote = activityQuote(activity);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(user: activity.actor, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(activityText(activity, AppLocalizations.of(context)!), style: AppTypography.bodyMedium()),
                if (quote != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, left: 8),
                    child: Text(
                      quote,
                      style: AppTypography.bodySmall(color: colors.mono005),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                if (date != null)
                  Text(DateFormat('HH:mm').format(date), style: AppTypography.bodySmall(color: colors.mono006)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
