import 'package:flutter/material.dart';

import 'package:snapshots/domain/capture/capture_frames.dart';
import 'package:snapshots/domain/record/record_models.dart';
import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';
import 'package:snapshots/presentation/shared/records/record_thumbnail.dart';

class RecordTile extends StatelessWidget {
  const RecordTile({
    super.key,
    required this.record,
    required this.masked,
    required this.onTap,
    this.onLongPress,
    this.customRatios = const [],
    this.tappable = true,
    this.onImageTap,
  });

  final SnapshotRecord record;
  final bool masked;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final List<CustomRatio> customRatios;
  final bool tappable;
  final VoidCallback? onImageTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.palette;
    final summary = record.tileSummary(masked);
    final child = SizedBox(
      height: 88,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            RecordThumbnail(
              record: record,
              size: 56,
              highlightBorder: onImageTap != null,
              onTap: onImageTap,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.recordTypeLabel(
                            record,
                            customRatios: customRatios,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.chinese(
                            size: 11,
                            height: 1.5,
                            color: colors.muted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.clockLabel(record),
                        style: AppText.chinese(
                          size: 11,
                          height: 1.5,
                          color: colors.muted,
                        ),
                      ),
                    ],
                  ),
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      summary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.chinese(
                        size: 14,
                        weight: FontWeight.w500,
                        height: 1.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: tappable
            ? InkWell(
              onTap: onTap,
              onLongPress: onLongPress,
              borderRadius: BorderRadius.circular(16),
              child: child,
            )
          : child,
    );
  }
}