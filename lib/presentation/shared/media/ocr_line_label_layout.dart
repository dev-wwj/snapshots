import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:snapshots/theme/app_text.dart';

/// Metrics and fitted type for drawing OCR text inside a perspective quad.
class OcrLineLabelLayout {
  const OcrLineLabelLayout({
    required this.origin,
    required this.angle,
    required this.fontSize,
    required this.maxLines,
    required this.boxWidth,
    required this.boxHeight,
    required this.ellipsis,
  });

  final Offset origin;
  final double angle;
  final double fontSize;
  final int maxLines;
  /// Local horizontal extent along the box top edge (full OCR bounds).
  final double boxWidth;
  /// Local vertical extent along the box left edge (full OCR bounds).
  final double boxHeight;
  final bool ellipsis;

  /// Origin is view-space top-left of the quad; text draws in rotated local space.
  static OcrLineLabelLayout? layout({
    required String text,
    required List<Offset> viewPts,
    required Color color,
    double minFontSize = 8,
    double maxFontSizeCap = 24,
    double lineHeight = 1.25,
  }) {
    if (viewPts.length != 4 || text.isEmpty) return null;

    final top = viewPts[0];
    final boxWidth = (viewPts[1] - top).distance;
    final boxHeight = (viewPts[3] - top).distance;
    if (boxWidth < 2 || boxHeight < 2) return null;

    final angle = math.atan2(
      viewPts[1].dy - top.dy,
      viewPts[1].dx - top.dx,
    );

    final maxFont = math.min(maxFontSizeCap, boxHeight / lineHeight);
    if (maxFont < minFontSize) return null;

    TextPainter fittedPainter({
      required double size,
      required int lines,
      required bool clipEllipsis,
    }) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: AppText.chinese(
            size: size,
            height: lineHeight,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: lines,
        ellipsis: clipEllipsis ? '…' : null,
      )..layout(maxWidth: boxWidth);
      return painter;
    }

    bool fits(TextPainter painter) {
      return !painter.didExceedMaxLines && painter.height <= boxHeight + 0.5;
    }

    for (var size = maxFont; size >= minFontSize; size -= 0.5) {
      final twoLineMin = size * lineHeight * 1.75;
      final maxLines = boxHeight >= twoLineMin ? 2 : 1;

      final painter = fittedPainter(
        size: size,
        lines: maxLines,
        clipEllipsis: false,
      );
      if (fits(painter)) {
        return OcrLineLabelLayout(
          origin: top,
          angle: angle,
          fontSize: size,
          maxLines: maxLines,
          boxWidth: boxWidth,
          boxHeight: boxHeight,
          ellipsis: false,
        );
      }
    }

    final fallback = fittedPainter(
      size: minFontSize,
      lines: 1,
      clipEllipsis: true,
    );
    if (fallback.width > 0) {
      return OcrLineLabelLayout(
        origin: top,
        angle: angle,
        fontSize: minFontSize,
        maxLines: 1,
        boxWidth: boxWidth,
        boxHeight: boxHeight,
        ellipsis: true,
      );
    }
    return null;
  }

  /// Draws when [layout] fails (tiny view box). Uses minimum readable size.
  static void paintBestEffort(
    Canvas canvas,
    String text,
    List<Offset> viewPts,
    Color color, {
    double lineHeight = 1.25,
  }) {
    final top = viewPts[0];
    final boxWidth = math.max((viewPts[1] - top).distance, 2.0);
    final boxHeight = math.max((viewPts[3] - top).distance, 2.0);
    final angle = math.atan2(
      viewPts[1].dy - top.dy,
      viewPts[1].dx - top.dx,
    );
    canvas.save();
    canvas.translate(top.dx, top.dy);
    canvas.rotate(angle);
    const size = 6.0;
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: AppText.chinese(
          size: size,
          height: lineHeight,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: boxWidth);
    if (painter.height <= boxHeight + 1) {
      painter.paint(canvas, Offset.zero);
    }
    canvas.restore();
  }

  void paint(Canvas canvas, String text, Color color, {double lineHeight = 1.25}) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(angle);
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: AppText.chinese(
          size: fontSize,
          height: lineHeight,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: maxLines,
      ellipsis: ellipsis ? '…' : null,
    )..layout(maxWidth: boxWidth);
    painter.paint(canvas, Offset.zero);
    canvas.restore();
  }
}