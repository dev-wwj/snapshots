import 'package:flutter/material.dart';

import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon.dart';

class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.onChanged, this.hint});

  final ValueChanged<String> onChanged;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.palette.border),
      ),
      child: Row(
        children: [
          const SspIcon('search', size: 20, tone: IconTone.muted),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              style: AppText.chinese(size: 14, height: 1.5),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hint ?? context.l10n.searchHint,
                hintStyle: AppText.chinese(
                  size: 14,
                  height: 1.5,
                  color: context.palette.tertiary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
