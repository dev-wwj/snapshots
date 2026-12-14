import 'package:flutter/material.dart';

import 'package:snapshots/theme/app_colors.dart';

enum SspButtonKind { primary, secondary, warning }

class SspButton extends StatelessWidget {
  const SspButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = SspButtonKind.secondary,
    this.height = 44,
  });

  final String label;
  final VoidCallback? onPressed;
  final SspButtonKind kind;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final primary = kind == SspButtonKind.primary;
    final warning = kind == SspButtonKind.warning;
    final background = warning
        ? colors.warningText
        : primary
            ? colors.action
            : colors.surface;
    final foreground = warning
        ? (colors.brightness == Brightness.dark
            ? colors.warningBackground
            : colors.onAction)
        : primary
            ? colors.onAction
            : colors.ink;
    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: primary || warning
            ? BorderSide.none
            : BorderSide(color: colors.border),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: foreground,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
