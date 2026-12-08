import 'dart:async';

import 'package:flutter/material.dart';

import 'package:front_end_flutter_tracker/presentation/components/app_icon.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

/// The design's toast: a black pill at the top center that hides itself.
abstract final class AppToast {
  static OverlayEntry? _current;
  static Timer? _timer;

  static void show(
    BuildContext context,
    String message, {
    String icon = 'confetti-fill',
    Duration duration = const Duration(seconds: 3),
  }) {
    hide();
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    final entry = OverlayEntry(
      builder: (context) => Positioned(
        top: 16,
        left: 0,
        right: 0,
        child: Center(
          child: Semantics(
            liveRegion: true,
            child: Material(
              color: colors.main001,
              shape: const StadiumBorder(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppIcon(icon, color: colors.mono0014),
                    const SizedBox(width: 8),
                    Text(
                      message,
                      style: AppTypography.bodyMedium(color: colors.mono0014)
                          .copyWith(fontWeight: FontWeight.w400, height: 16 / 14),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(entry);
    _current = entry;
    _timer = Timer(duration, hide);
  }

  static void hide() {
    _timer?.cancel();
    _timer = null;
    _current?.remove();
    _current = null;
  }
}
