import 'package:flutter/material.dart';

import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/theme/app_text.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon_button.dart';

class FlowHeader extends StatelessWidget {
  const FlowHeader({
    super.key,
    required this.title,
    required this.onBack,
    this.trailingIcon,
    this.onTrailing,
    this.trailingTooltip,
  });

  final String title;
  final VoidCallback onBack;
  final String? trailingIcon;
  final VoidCallback? onTrailing;
  final String? trailingTooltip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: SizedBox(
        height: 48,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SspIconButton(
              icon: 'chevron_left',
              onPressed: onBack,
              tooltip: context.l10n.back,
              showBackground: false,
              minSize: 48,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.chinese(
                  size: 16,
                  weight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
            ),
            if (trailingIcon != null && onTrailing != null) ...[
              const SizedBox(width: 10),
              SspIconButton(
                icon: trailingIcon!,
                onPressed: onTrailing,
                tooltip: trailingTooltip,
                showBackground: false,
                minSize: 48,
              ),
            ],
          ],
        ),
      ),
    );
  }
}