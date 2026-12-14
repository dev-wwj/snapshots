import 'package:flutter/material.dart';

import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon.dart';

class SspIconButton extends StatelessWidget {
  const SspIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.tone = IconTone.ink,
    this.size = 20,
    this.showBackground = true,
    this.minSize = 44,
  });

  final String icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final IconTone tone;
  final double size;
  final bool showBackground;
  final double minSize;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: showBackground ? context.palette.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: minSize,
            height: minSize,
            child: Center(
              child: SspIcon(icon, size: size, tone: tone),
            ),
          ),
        ),
      ),
    );
  }
}
