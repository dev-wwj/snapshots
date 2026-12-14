import 'package:flutter/material.dart';

import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon.dart';

class PrivacyNotice extends StatelessWidget {
  const PrivacyNotice(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SspIcon('shield', size: 15, tone: IconTone.action),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: context.palette.muted,
              height: 1,
            ),
          ),
        ),
      ],
    );
  }
}
