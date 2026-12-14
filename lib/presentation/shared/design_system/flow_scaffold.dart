import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:snapshots/presentation/shared/design_system/flow_header.dart';

class FlowScaffold extends StatelessWidget {
  const FlowScaffold({
    super.key,
    required this.title,
    this.trailingIcon,
    this.onTrailing,
    required this.child,
    this.trailingTooltip,
  });

  final String title;
  final String? trailingIcon;
  final VoidCallback? onTrailing;
  final String? trailingTooltip;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            FlowHeader(
              title: title,
              onBack: () => context.pop(),
              trailingIcon: trailingIcon,
              trailingTooltip: trailingTooltip,
              onTrailing: onTrailing,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
