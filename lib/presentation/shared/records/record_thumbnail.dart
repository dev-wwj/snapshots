import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:snapshots/domain/capture/capture_frames.dart';
import 'package:snapshots/domain/record/record_models.dart';
import 'package:snapshots/application/providers/record_store_provider.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon.dart';

class RecordThumbnail extends ConsumerWidget {
  const RecordThumbnail({
    super.key,
    required this.record,
    this.size = 44,
    this.highlightBorder = false,
    this.onTap,
  });

  final SnapshotRecord record;
  final double size;
  final bool highlightBorder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.read(recordStoreProvider.notifier);
    final path = actions.mediaPathFor(record, crop: true);
    final colors = context.palette;
    Widget child;
    if (path != null && File(path).existsSync()) {
      child = ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          File(path),
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    } else {
      final icon = switch (record.group) {
        FrameGroup.certificate => 'contact',
        FrameGroup.plate => 'car',
        _ => 'text',
      };
      child = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: colors.surfaceSelected,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: SspIcon(icon, size: 22, tone: IconTone.action),
        ),
      );
    }
    if (highlightBorder) {
      child = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.action, width: 2),
        ),
        child: child,
      );
    }
    if (onTap == null) return child;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: child,
      ),
    );
  }
}