import 'package:flutter/material.dart';

import 'package:snapshots/domain/store/library_grouping.dart';
import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';

class LibraryGroupButton extends StatelessWidget {
  const LibraryGroupButton({
    super.key,
    required this.grouping,
    required this.onSelected,
  });

  final LibraryGrouping grouping;
  final ValueChanged<LibraryGrouping> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.palette;
    final label = grouping == LibraryGrouping.time
        ? l10n.groupByTime
        : l10n.groupByType;
    return MenuAnchor(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(colors.surface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colors.border),
          ),
        ),
      ),
      alignmentOffset: const Offset(0, 8),
      menuChildren: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            l10n.groupByTitle,
            style: AppText.chinese(size: 12, height: 1.5, color: colors.muted),
          ),
        ),
        _option(
          context,
          label: l10n.groupByTime,
          selected: grouping == LibraryGrouping.time,
          onPressed: () => onSelected(LibraryGrouping.time),
        ),
        _option(
          context,
          label: l10n.groupByType,
          selected: grouping == LibraryGrouping.type,
          onPressed: () => onSelected(LibraryGrouping.type),
        ),
      ],
      builder: (context, controller, child) {
        return InkWell(
          onTap: () {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
            }
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SspIcon('sort', size: 14, tone: IconTone.action),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: AppText.chinese(
                    size: 11,
                    height: 1.5,
                    color: colors.action,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _option(
    BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback onPressed,
  }) {
    final colors = context.palette;
    return MenuItemButton(
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(
          selected ? colors.surfaceSelected : Colors.transparent,
        ),
      ),
      onPressed: onPressed,
      trailingIcon: selected
          ? const SspIcon('check', size: 16, tone: IconTone.action)
          : const SizedBox(width: 16),
      child: Text(
        label,
        style: AppText.chinese(
          size: 13,
          height: 1.5,
          color: selected ? colors.action : colors.ink,
        ),
      ),
    );
  }
}
