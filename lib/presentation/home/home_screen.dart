import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:front_end_flutter_tracker/presentation/home/widgets/home_app_bar.dart';
import 'package:front_end_flutter_tracker/presentation/home/widgets/home_side_pane.dart';

/// Shell of every signed-in screen: side pane, app bar and the current
/// section's navigator.
class HomeScreen extends StatelessWidget {
  const HomeScreen({required this.shell, required this.location, super.key});

  /// Windows at least this wide show the side pane with labels.
  static const expandedPaneBreakpoint = 1280.0;

  final StatefulNavigationShell shell;
  final String location;

  void _openSection(int index) {
    // Tapping the current section again returns to its first screen.
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          HomeSidePane(
            expanded: constraints.maxWidth >= expandedPaneBreakpoint,
            selectedIndex: shell.currentIndex,
            onSelected: _openSection,
          ),
          Expanded(
            child: Scaffold(
              appBar: HomeAppBar(location: location),
              body: shell,
            ),
          ),
        ],
      ),
    );
  }
}
