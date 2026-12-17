import 'package:flutter/material.dart';

import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';

import 'navi_item.dart';
import 'tablet_scope.dart';

/// Left navigation rail for iPad. Capture, records, then settings.
class IpadRail extends StatelessWidget {
  const IpadRail({super.key, required this.location, required this.onSelect});

  final String location;
  final ValueChanged<String> onSelect;

  bool get _records =>
      location.startsWith('/library') || location.startsWith('/records');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(right: BorderSide(color: colors.border)),
      ),
      child: SizedBox(
        width: ShellLayout.railWidth,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 12, 0, 12),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  l10n.appTitle,
                  textAlign: TextAlign.center,
                  style: AppText.chinese(
                    size: 13,
                    weight: FontWeight.w700,
                    color: colors.ink,
                  ),
                ),
              ),
              NaviItem(
                label: l10n.navCapture,
                icon: 'scan',
                selected: location.startsWith('/capture'),
                onTap: () => onSelect('/capture'),
              ),
              NaviItem(
                label: l10n.navRecords,
                icon: 'files',
                selected: _records,
                onTap: () => onSelect('/library'),
              ),
              NaviItem(
                label: l10n.navSettings,
                icon: 'settings',
                selected: location.startsWith('/settings'),
                onTap: () => onSelect('/settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
