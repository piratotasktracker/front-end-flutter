import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/router.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

extension AppSectionLabel on AppSection {
  String label(AppLocalizations l10n) => switch (this) {
        AppSection.dashboard => l10n.dashboard,
        AppSection.settings => l10n.settings,
        AppSection.cicd => l10n.cicd,
        AppSection.modules => l10n.modules,
        AppSection.documentation => l10n.documentation,
      };
}

class HomeSidePane extends StatelessWidget {
  const HomeSidePane({
    required this.expanded,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  static const expandedWidth = 300.0;
  static const compactWidth = 72.0;

  final bool expanded;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: expanded ? expandedWidth : compactWidth,
      decoration: BoxDecoration(
        color: colors.mono0014,
        border: Border(right: BorderSide(color: colors.mono0010)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: expanded ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: 64,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: expanded ? 24 : 0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset('assets/svg/skull-fill.svg', height: 24, width: 24),
                    if (expanded) ...[
                      const SizedBox(width: 8),
                      const Text(
                        'Pirato',
                        style: TextStyle(fontSize: 24, fontFamily: 'Onest', fontWeight: FontWeight.w700),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            for (final section in AppSection.values) ...[
              _SidePaneItem(
                label: section.label(l10n),
                icon: section.icon,
                expanded: expanded,
                selected: section.index == selectedIndex,
                onTap: () => onSelected(section.index),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _SidePaneItem extends StatelessWidget {
  const _SidePaneItem({
    required this.label,
    required this.icon,
    required this.expanded,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String icon;
  final bool expanded;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    final item = InkWell(
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          color: selected ? colors.mono0012 : null,
          borderRadius: const BorderRadius.all(Radius.circular(8)),
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
          children: [
            SvgPicture.asset(icon, height: 16, width: 16),
            if (expanded) ...[
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: AppTypography.bodyMedium(), overflow: TextOverflow.ellipsis)),
            ],
          ],
        ),
      ),
    );
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: expanded ? item : Tooltip(message: label, child: SizedBox(width: 56, child: item)),
      ),
    );
  }
}
