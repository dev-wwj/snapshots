import 'package:flutter/material.dart';

import 'package:snapshots/theme/app_colors.dart';

import 'tablet_scope.dart';

/// Left pane, center fold, right pane. From Penpot `08 页面-iPhone Duo`.
class DuoHinge extends StatelessWidget {
  const DuoHinge({super.key, required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: left),
        VerticalDivider(
          width: ShellLayout.duoHinge,
          thickness: 1,
          color: colors.border,
        ),
        Expanded(child: right),
      ],
    );
  }
}
