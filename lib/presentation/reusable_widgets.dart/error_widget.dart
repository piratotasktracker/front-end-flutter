import 'package:flutter/material.dart';

import 'package:front_end_flutter_tracker/localization/app_localizations.dart';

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
          if (onRetry != null) TextButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    );
  }
}
