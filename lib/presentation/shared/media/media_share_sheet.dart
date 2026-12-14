import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:snapshots/data/copy_image_clipboard.dart';
import 'package:snapshots/data/save_record_media.dart';
import 'package:snapshots/data/share_targets.dart';
import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';

class MediaShareSheet extends StatefulWidget {
  const MediaShareSheet({super.key, this.imagePath, this.text = ''});

  final String? imagePath;
  final String text;

  static Future<void> show(
    BuildContext context, {
    String? imagePath,
    String text = '',
  }) {
    final colors = context.palette;
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => MediaShareSheet(imagePath: imagePath, text: text),
    );
  }

  @override
  State<MediaShareSheet> createState() => _MediaShareSheetState();
}

class _MediaShareSheetState extends State<MediaShareSheet> {
  late final Future<List<ShareTarget>> _targets = loadShareTargets(
    imagePath: _hasImage ? widget.imagePath : null,
    text: widget.text,
  );

  bool get _hasImage {
    final path = widget.imagePath;
    return path != null && File(path).existsSync();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.palette;
    return SafeArea(
      child: FutureBuilder<List<ShareTarget>>(
        future: _targets,
        builder: (context, snapshot) {
          final targets = snapshot.data ?? const <ShareTarget>[];
          return LayoutBuilder(
            builder: (context, constraints) {
              final actions = <Widget>[
                if (_hasImage)
                  _Action(
                    label: l10n.save,
                    tile: colors.surfaceSubtle,
                    labelColor: colors.muted,
                    onTap: () => _save(context),
                    child: const SspIcon(
                      'download',
                      size: 20,
                      tone: IconTone.ink,
                    ),
                  ),
                _Action(
                  label: l10n.copy,
                  tile: colors.surfaceSubtle,
                  labelColor: colors.muted,
                  onTap: () => _copy(context),
                  child: const SspIcon('copy', size: 20, tone: IconTone.ink),
                ),
                for (final target in targets)
                  _Action(
                    label: target.title,
                    tile: colors.surfaceSubtle,
                    labelColor: colors.muted,
                    onTap: () => _open(context, target),
                    child: _TargetIcon(target: target, color: colors.ink),
                  ),
              ];
              final viewport = constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : MediaQuery.sizeOf(context).width;
              final rowWidth = math.max(viewport, actions.length * 84.0);
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: SizedBox(
                  width: rowWidth,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: actions,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _save(BuildContext context) async {
    final path = widget.imagePath;
    if (path == null) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    try {
      final result = await saveRecordImage(path);
      final message = switch (result.kind) {
        ImageSaveKind.album => l10n.savedToAlbum,
        ImageSaveKind.file => l10n.savedToPictures(result.path ?? ''),
      };
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.imageSaveFailed)));
    }
  }

  Future<void> _copy(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    final kind = await copyImageAndText(
      imagePath: widget.imagePath,
      text: widget.text,
    );
    final message = switch (kind) {
      ClipboardCopyKind.imageAndText => l10n.imageCopied,
      ClipboardCopyKind.textOnly => l10n.copied,
      ClipboardCopyKind.failed => l10n.imageClipboardUnsupported,
    };
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _open(BuildContext context, ShareTarget target) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    final opened = await shareToTarget(
      target,
      imagePath: _hasImage ? widget.imagePath : null,
      text: widget.text,
    );
    if (opened) return;
    messenger.showSnackBar(SnackBar(content: Text(l10n.shareOpenFailed)));
  }
}

class _TargetIcon extends StatelessWidget {
  const _TargetIcon({required this.target, required this.color});

  final ShareTarget target;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final icon = target.icon;
    if (icon != null && icon.isNotEmpty) {
      return Image.memory(icon, width: 28, height: 28, fit: BoxFit.contain);
    }
    final mark = target.title.substring(0, 1);
    return Text(mark, style: AppText.chinese(size: 16, color: color));
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.label,
    required this.tile,
    required this.labelColor,
    required this.onTap,
    required this.child,
  });

  final String label;
  final Color tile;
  final Color labelColor;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: tile, shape: BoxShape.circle),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(child: child),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppText.chinese(size: 11, color: labelColor),
            ),
          ],
        ),
      ),
    );
  }
}
