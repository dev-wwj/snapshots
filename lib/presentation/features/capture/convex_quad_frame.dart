import 'package:flutter/material.dart';

import 'package:snapshots/domain/capture/crop_region.dart';
import 'package:snapshots/theme/app_colors.dart';

/// Dashed convex quadrilateral with four drag handles.
/// A corner move that would break convexity is ignored.
class ConvexQuadFrame extends StatelessWidget {
  const ConvexQuadFrame({
    super.key,
    required this.crop,
    this.dimOutside = true,
  });

  final CropRegion crop;
  final bool dimOutside;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final pixels = crop.toPixel(size);
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _DashedQuadPainter(
                crop: crop,
                color: colors.cameraText,
                dim: dimOutside ? colors.captureGlass : null,
              ),
            ),
            for (final center in pixels)
              _Handle(
                center: center,
                color: colors.action,
                ring: colors.ink,
              ),
          ],
        );
      },
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle({
    required this.center,
    required this.color,
    required this.ring,
  });

  final Offset center;
  final Color color;
  final Color ring;

  @override
  Widget build(BuildContext context) {
    const visual = 14.0;
    return Positioned(
      left: center.dx - visual / 2,
      top: center.dy - visual / 2,
      child: IgnorePointer(
        child: Container(
          width: visual,
          height: visual,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: ring, width: 2),
          ),
        ),
      ),
    );
  }
}

class _DashedQuadPainter extends CustomPainter {
  _DashedQuadPainter({
    required this.crop,
    required this.color,
    required this.dim,
  });

  final CropRegion crop;
  final Color color;
  final Color? dim;

  @override
  void paint(Canvas canvas, Size size) {
    final px = crop.toPixel(size);
    final path = Path()
      ..moveTo(px[0].dx, px[0].dy)
      ..lineTo(px[1].dx, px[1].dy)
      ..lineTo(px[2].dx, px[2].dy)
      ..lineTo(px[3].dx, px[3].dy)
      ..close();

    if (dim != null) {
      canvas.save();
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Offset.zero & size)
          ..addPath(path, Offset.zero),
      );
      canvas.drawRect(Offset.zero & size, Paint()..color = dim!);
      canvas.restore();
    }

    final dashed = Path();
    const dash = 6.0;
    const gap = 4.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dash).clamp(0, metric.length).toDouble();
        dashed.addPath(metric.extractPath(distance, next), Offset.zero);
        distance = next + gap;
      }
    }
    canvas.drawPath(
      dashed,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _DashedQuadPainter oldDelegate) {
    return oldDelegate.crop != crop || oldDelegate.color != color;
  }
}