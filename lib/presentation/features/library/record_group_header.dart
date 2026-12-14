import 'package:flutter/material.dart';

import 'package:snapshots/presentation/shared/design_system/ssp_icon.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';

class RecordGroupHeader extends StatelessWidget {
  const RecordGroupHeader({
    super.key,
    required this.title,
    required this.expanded,
    required this.onTap,
  });

  final String title;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 28,
        child: Row(
          children: [
            Text(
              title,
              style: AppText.chinese(size: 12, height: 1.5, color: colors.muted),
            ),
            const Spacer(),
            SspIcon(
              expanded ? 'chevron_down' : 'chevron_right',
              size: 16,
              tone: IconTone.muted,
            ),
          ],
        ),
      ),
    );
  }
}
