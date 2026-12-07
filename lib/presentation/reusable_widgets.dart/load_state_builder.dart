import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:front_end_flutter_tracker/bloc/load_cubit.dart';
import 'package:front_end_flutter_tracker/presentation/reusable_widgets.dart/error_widget.dart';

/// Builds the loaded data of a [LoadCubit], with a spinner and a retryable
/// error in a box of [placeholderHeight] otherwise.
class LoadStateBuilder<C extends LoadCubit<T>, T> extends StatelessWidget {
  const LoadStateBuilder({required this.builder, this.placeholderHeight = 168, super.key});

  final Widget Function(BuildContext context, T data) builder;
  final double placeholderHeight;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<C, LoadState<T>>(
      builder: (context, state) => switch (state) {
        Loaded(:final data) => builder(context, data),
        Loading() => SizedBox(height: placeholderHeight, child: const Center(child: CircularProgressIndicator())),
        LoadFailed(:final error) => SizedBox(
            height: placeholderHeight,
            child: ErrorTextWidget(message: error.result, onRetry: context.read<C>().load),
          ),
      },
    );
  }
}
