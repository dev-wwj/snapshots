import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Fixed dot grid. A gradient band sweeps top to bottom.
/// Only dots inside the band light up with the gradient.
/// Dots above and below the band stay fully transparent.
class ScanMatrix extends StatelessWidget {
  const ScanMatrix({
    super.key,
    required this.dot,
    required this.hot,
    required this.bandTop,
    required this.bandHeight,
  });

  final Color dot;
  final Color hot;
  final double bandTop;
  final double bandHeight;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: ScanMatrixPainter(
        dot: dot,
        hot: hot,
        bandTop: bandTop,
        bandHeight: bandHeight,
      ),
    );
  }
}

class ScanMatrixPainter extends CustomPainter {
  const ScanMatrixPainter({
    required this.dot,
    required this.hot,
    required this.bandTop,
    required this.bandHeight,
  });

  final Color dot;
  final Color hot;
  final double bandTop;
  final double bandHeight;
  static const gap = 5.0;
  static const size = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < ScanMatrixPainter.size ||
        size.height < ScanMatrixPainter.size) {
      return;
    }
    if (bandHeight <= 0) return;
    final cols = math.max(3, ((size.width - 2) / gap).floor());
    final rows = math.max(3, ((size.height - 2) / gap).floor());
    final ox = (size.width - (cols - 1) * gap) / 2;
    final oy = (size.height - (rows - 1) * gap) / 2;
    final top = bandTop;
    for (var row = 0; row < rows; row++) {
      final y = oy + row * gap;
      final t = (y - top) / bandHeight;
      if (t <= 0 || t >= 1) continue;
      final opacity = math.pow(t, 1.45).toDouble();
      if (opacity < 0.02) continue;
      final Color color;
      if (t > 0.75) {
        final blend = (t - 0.75) / 0.25;
        final r = dot.r + (hot.r - dot.r) * blend;
        final g = dot.g + (hot.g - dot.g) * blend;
        final b = dot.b + (hot.b - dot.b) * blend;
        color = Color.fromRGBO(r.round(), g.round(), b.round(), opacity);
      } else {
        color = dot.withValues(alpha: opacity);
      }
      final paint = Paint()..color = color;
      for (var col = 0; col < cols; col++) {
        canvas.drawCircle(
          Offset(ox + col * gap, y),
          ScanMatrixPainter.size / 2,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(ScanMatrixPainter oldDelegate) {
    return oldDelegate.dot != dot ||
        oldDelegate.hot != hot ||
        oldDelegate.bandTop != bandTop ||
        oldDelegate.bandHeight != bandHeight;
  }
}
