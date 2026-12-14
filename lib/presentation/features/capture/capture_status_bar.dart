import 'package:flutter/material.dart';

import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';

/// Replaces template tabs while recognition runs or on inline result.
class CaptureStatusBar extends StatelessWidget {
  const CaptureStatusBar({super.key, required this.label});

  final String label;

  static const height = 44.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppText.chinese(
            size: 12,
            height: 1.5,
            color: context.palette.muted,
          ),
        ),
      ),
    );
  }
}