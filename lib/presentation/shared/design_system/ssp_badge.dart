import 'package:flutter/material.dart';

import 'package:snapshots/theme/app_colors.dart';

enum SspBadgeTone { success, neutral, warning }

class SspBadge extends StatelessWidget {
  const SspBadge(this.label, {super.key, this.tone = SspBadgeTone.success});

  final String label;
  final SspBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final Color background;
    final Color foreground;
    switch (tone) {
      case SspBadgeTone.success:
        background = context.palette.surfaceSelected;
        foreground = context.palette.action;
      case SspBadgeTone.neutral:
        background = context.palette.surfaceSubtle;
        foreground = context.palette.muted;
      case SspBadgeTone.warning:
        background = context.palette.warningBackground;
        foreground = context.palette.warningText;
    }
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: foreground,
            height: 1,
          ),
        ),
      ),
    );
  }
}
