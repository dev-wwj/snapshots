import 'package:flutter/widgets.dart';

import 'tablet_scope.dart';

/// Which shell the window uses. The cases do not overlap.
enum AppFormFactor { phone, duoOuter, duoInner, tablet, desktop }

/// Desktop follows the OS (or a test override), including a small window.
/// An open iPhone Duo is checked before the iPad size, because its short
/// side is over 600. A closed Duo is the short wide cover, not a 390 phone.
/// iOS and Android use tablet when the shortest side is at least 600.
/// Every other size is phone.
AppFormFactor resolveAppFormFactor({
  required bool desktop,
  required Size size,
}) {
  if (desktop) return AppFormFactor.desktop;
  if (ShellLayout.isDuoInnerSize(size)) return AppFormFactor.duoInner;
  if (ShellLayout.isTabletSize(size)) return AppFormFactor.tablet;
  if (ShellLayout.isDuoOuterSize(size)) return AppFormFactor.duoOuter;
  return AppFormFactor.phone;
}

/// Single lookup for shell, split, and column width.
class AppFormFactorScope extends InheritedWidget {
  const AppFormFactorScope({
    super.key,
    required this.factor,
    required super.child,
  });

  final AppFormFactor factor;

  static AppFormFactor of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AppFormFactorScope>();
    return scope?.factor ?? AppFormFactor.phone;
  }

  @override
  bool updateShouldNotify(AppFormFactorScope oldWidget) =>
      factor != oldWidget.factor;
}
