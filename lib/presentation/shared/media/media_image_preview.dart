import 'dart:io';

import 'package:flutter/material.dart';
import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/presentation/shared/media/media_share_sheet.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_icon_button.dart';

class MediaImagePreview extends StatelessWidget {
  const MediaImagePreview({
    super.key,
    required this.imagePath,
    this.text = '',
  });

  final String imagePath;
  final String text;

  static Future<void> show(
    BuildContext context, {
    required String imagePath,
    String text = '',
  }) {
    return Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        opaque: true,
        fullscreenDialog: true,
        pageBuilder: (context, animation, secondaryAnimation) {
          return MediaImagePreview(imagePath: imagePath, text: text);
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.palette;
    return Scaffold(
      backgroundColor: colors.mediaPreviewScrim,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    SspIconButton(
                      icon: 'close',
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: l10n.close,
                      showBackground: false,
                      minSize: 48,
                      tone: IconTone.onAction,
                    ),
                    const Spacer(),
                    SspIconButton(
                      icon: 'share',
                      onPressed: () => MediaShareSheet.show(
                        context,
                        imagePath: imagePath,
                        text: text,
                      ),
                      tooltip: l10n.shareImage,
                      showBackground: false,
                      minSize: 48,
                      tone: IconTone.onAction,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: InteractiveViewer(
                      minScale: 1,
                      maxScale: 4,
                      child: Image.file(
                        File(imagePath),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}