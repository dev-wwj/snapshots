import 'package:flutter/material.dart';

import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon.dart';

class NaviItem extends StatelessWidget {
  const NaviItem({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = selected ? IconTone.action : IconTone.muted;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected
                  ? context.palette.surfaceSelected
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: SspIcon(icon, size: 20, tone: tone),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: AppText.chinese(
              size: 11,
              weight: selected ? FontWeight.w700 : FontWeight.w400,
              color: tone.of(context.palette),
            ),
          ),
        ],
      ),
    );
  }
}
