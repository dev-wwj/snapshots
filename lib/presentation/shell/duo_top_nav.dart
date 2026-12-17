import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';

/// Text nav along the top of the Duo inner left pane.
class DuoTopNav extends StatelessWidget {
  const DuoTopNav({super.key, required this.location});

  final String location;

  bool get _records =>
      location.startsWith('/library') || location.startsWith('/records');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Row(
        children: [
          _item(
            context,
            label: l10n.navRecords,
            selected: _records,
            onTap: () => context.go('/library'),
          ),
          _item(
            context,
            label: l10n.navCapture,
            selected: location.startsWith('/capture'),
            onTap: () => context.go('/capture'),
          ),
          _item(
            context,
            label: l10n.navSettings,
            selected: location.startsWith('/settings'),
            onTap: () => context.go('/settings'),
          ),
        ],
      ),
    );
  }

  Widget _item(
    BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final colors = context.palette;
    return Expanded(
      child: Center(
        child: Material(
          color: selected ? colors.surfaceSelected : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: AppText.chinese(
                  size: 13,
                  weight: FontWeight.w600,
                  color: selected ? colors.action : colors.muted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
