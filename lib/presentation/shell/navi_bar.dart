import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/font_gate_stub.dart'
    if (dart.library.io) 'package:snapshots/theme/font_gate_io.dart';

import 'navi_item.dart';

class NaviBar extends StatelessWidget {
  const NaviBar({super.key, required this.location, required this.onSelect});

  final String location;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: colors.navBarShadow,
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: _barSurface(
          colors: colors,
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                Expanded(
                  child: NaviItem(
                    label: l10n.navRecords,
                    icon: 'files',
                    selected: location.startsWith('/library'),
                    onTap: () => onSelect('/library'),
                  ),
                ),
                Expanded(
                  child: NaviItem(
                    label: l10n.navCapture,
                    icon: 'scan',
                    selected: location.startsWith('/capture'),
                    onTap: () => onSelect('/capture'),
                  ),
                ),
                Expanded(
                  child: NaviItem(
                    label: l10n.navSettings,
                    icon: 'settings',
                    selected: location.startsWith('/settings'),
                    onTap: () => onSelect('/settings'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _barSurface({required AppPalette colors, required Widget child}) {
  final fill = DecoratedBox(
    decoration: BoxDecoration(
      color: colors.navGlass,
      borderRadius: BorderRadius.circular(32),
      border: Border.all(color: colors.navGlassStroke),
    ),
    child: child,
  );
  if (storeScreenshot) return fill;
  return BackdropFilter(
    filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
    child: fill,
  );
}
