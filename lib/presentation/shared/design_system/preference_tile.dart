import 'package:flutter/material.dart';

import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_switch.dart';

class PreferenceTile extends StatelessWidget {
  const PreferenceTile({
    super.key,
    required this.title,
    required this.subtitle,
    this.value,
    this.onChanged,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final bool? value;
  final ValueChanged<bool>? onChanged;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.palette.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap:
            onTap ??
            (onChanged == null || value == null
                ? null
                : () => onChanged!(!value!)),
        borderRadius: BorderRadius.circular(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 86),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppText.chinese(
                          size: 15,
                          weight: FontWeight.w500,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle,
                        style: AppText.chinese(
                          size: onTap == null ? 11 : 13,
                          height: 1.5,
                          color: context.palette.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (value != null)
                  IgnorePointer(
                    child: SspSwitch(value: value!, onChanged: (_) {}),
                  ),
                if (onTap != null)
                  const SspIcon('chevron_right', size: 20, tone: IconTone.ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
