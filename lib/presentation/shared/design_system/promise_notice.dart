import 'package:flutter/material.dart';

import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon.dart';

class PromiseNotice extends StatelessWidget {
  const PromiseNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.palette.surfaceSelected,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const SspIcon('shield', size: 24, tone: IconTone.action),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.promiseTitle,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                    color: context.palette.action,
                  ),
                ),
                Text(
                  context.l10n.promiseBody,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.5,
                    color: context.palette.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
