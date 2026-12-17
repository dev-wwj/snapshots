import 'package:flutter/material.dart';

import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/presentation/shell/tablet_scope.dart';

/// Records master column plus detail, from the iPad library boards.
class LibrarySplit extends StatelessWidget {
  const LibrarySplit({
    super.key,
    required this.list,
    required this.detail,
  });

  final Widget list;
  final Widget detail;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: ShellLayout.splitMaster, child: list),
        VerticalDivider(width: 1, thickness: 1, color: colors.border),
        Expanded(child: detail),
      ],
    );
  }
}
