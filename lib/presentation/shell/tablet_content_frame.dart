import 'package:flutter/widgets.dart';

import 'app_form_factor.dart';
import 'tablet_scope.dart';

/// Centers a column at [ShellLayout.contentMax] on iPad. Phone layout is unchanged.
class TabletContentFrame extends StatelessWidget {
  const TabletContentFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (AppFormFactorScope.of(context) != AppFormFactor.tablet) return child;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ShellLayout.contentMax),
        child: child,
      ),
    );
  }
}
