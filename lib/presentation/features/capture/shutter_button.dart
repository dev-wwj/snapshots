import 'package:flutter/material.dart';

import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon.dart';

class ShutterButton extends StatelessWidget {
  const ShutterButton({super.key, required this.onTap});

  final VoidCallback onTap;

  static const visualSize = 64.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.l10n.shutter,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: visualSize,
          height: visualSize,
          child: Center(
            child: SspIcon('shutter', size: visualSize, tone: IconTone.action),
          ),
        ),
      ),
    );
  }
}