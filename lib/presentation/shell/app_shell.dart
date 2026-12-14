import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:snapshots/platform/capture_capability.dart';
import 'package:snapshots/app/app.dart' show DesktopScope;
import 'desktop_side_nav.dart';
import 'navi_bar.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  static const barHeight = 64.0;
  static const barGap = 12.0;

  @override
  Widget build(BuildContext context) {
    if (DesktopScope.of(context)) {
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              DesktopSideNav(
                location: location,
                onSelect: (path) => context.go(path),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      );
    }
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.only(bottom: barHeight + barGap + bottom),
                child: child,
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: barGap + bottom,
              child: NaviBar(
                location: location,
                onSelect: (path) => context.go(path),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
