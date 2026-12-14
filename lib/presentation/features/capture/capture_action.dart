import 'package:flutter/material.dart';

import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon.dart';

class CaptureAction extends StatelessWidget {
  const CaptureAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 72,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SspIcon(icon, size: 24, tone: IconTone.cameraMuted),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppText.chinese(
                  size: 12,
                  color: context.palette.cameraMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}