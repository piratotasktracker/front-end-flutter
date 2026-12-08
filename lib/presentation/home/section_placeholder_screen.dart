import 'package:flutter/material.dart';

import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/home/widgets/home_side_pane.dart';
import 'package:front_end_flutter_tracker/router.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

/// Stands in for side pane sections that have no design yet.
class SectionPlaceholderScreen extends StatelessWidget {
  const SectionPlaceholderScreen({required this.section, super.key});

  final AppSection section;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(section.label(l10n), style: AppTypography.titleLarge()),
          const SizedBox(height: 16),
          Text(
            l10n.coming_soon,
            style: AppTypography.bodyMedium(color: DependencyInjectionManager.sl<IAppColorScheme>().mono005),
          ),
        ],
      ),
    );
  }
}
