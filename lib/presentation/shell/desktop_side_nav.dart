import 'package:flutter/material.dart';

import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';

class DesktopSideNav extends StatelessWidget {
  const DesktopSideNav({
    super.key,
    required this.location,
    required this.onSelect,
  });

  final String location;
  final ValueChanged<String> onSelect;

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
        width: 220,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 28, 12, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.appTitle,
                      style: AppText.chinese(
                        size: 20,
                        weight: FontWeight.w700,
                        color: colors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.desktopPlatform,
                      style: AppText.chinese(size: 12, color: colors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
              _Item(
                label: l10n.desktopNavCapture,
                selected: location.startsWith('/capture'),
                onTap: () => onSelect('/capture'),
              ),
              _Item(
                label: l10n.navRecords,
                selected: location.startsWith('/library'),
                onTap: () => onSelect('/library'),
              ),
              _Item(
                label: l10n.navSettings,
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

class _Item extends StatelessWidget {
  const _Item({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? colors.surfaceSelected : colors.surface,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 40,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Text(
                  label,
                  style: AppText.chinese(
                    size: 15,
                    weight: selected ? FontWeight.w700 : FontWeight.w400,
                    color: selected ? colors.action : colors.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
