import 'package:flutter/material.dart';

import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon.dart';

/// Borderless flash control on the viewfinder (40×40 hit, 24×24 glyph).
class CaptureFlashButton extends StatelessWidget {
  const CaptureFlashButton({
    super.key,
    required this.on,
    required this.onPressed,
  });

  final bool on;
  final VoidCallback onPressed;

  static const hitSize = 40.0;
  static const iconSize = 24.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      button: true,
      toggled: on,
      label: on ? l10n.flashOn : l10n.flashOff,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: hitSize,
            height: hitSize,
            child: Center(
              child: _FlashIcon(on: on),
            ),
          ),
        ),
      ),
    );
  }
}

class _FlashIcon extends StatelessWidget {
  const _FlashIcon({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    return SspIcon(
      on ? 'zap' : 'zap_off',
      size: CaptureFlashButton.iconSize,
      tone: IconTone.cameraText,
    );
  }
}