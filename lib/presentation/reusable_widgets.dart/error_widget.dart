import 'package:flutter/material.dart';

import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_button.dart';

class ErrorTextWidget extends StatelessWidget {
  const ErrorTextWidget({super.key, this.message, this.onRetry});

  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message ?? l10n.something_went_wrong, textAlign: TextAlign.center),
          if (onRetry != null) AppButton.text(label: l10n.retry, onPressed: onRetry, size: AppButtonSize.small),
        ],
      ),
    );
  }
}
