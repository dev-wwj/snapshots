import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_perspective_crop/flutter_perspective_crop.dart';
import 'package:image/image.dart' as img;

class PerspectiveWarpResult {
  const PerspectiveWarpResult({
    required this.bytes,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;
  final int width;
  final int height;

  int get shortSidePx => width < height ? width : height;
}

/// Stores the pixels inside the quad, then a homography warp makes the rectangle.
class PerspectiveWarp {
  const PerspectiveWarp._();

  static Uint8List? cropBounds({
    required Uint8List sourceBytes,
    required List<Offset> cornersNormalized,
  }) {
    final decoded = img.decodeImage(sourceBytes);
    if (decoded == null || cornersNormalized.length != 4) return null;
    final w = decoded.width;
    final h = decoded.height;
    var minX = w;
    var minY = h;
    var maxX = 0;
    var maxY = 0;
    for (final corner in cornersNormalized) {
      final x = (corner.dx * w).round();
      final y = (corner.dy * h).round();
      minX = math.min(minX, x);
      minY = math.min(minY, y);
      maxX = math.max(maxX, x);
      maxY = math.max(maxY, y);
    }
    minX = minX.clamp(0, w - 1);
    minY = minY.clamp(0, h - 1);
    maxX = maxX.clamp(minX + 1, w);
    maxY = maxY.clamp(minY + 1, h);
    final crop = img.copyCrop(
      decoded,
      x: minX,
      y: minY,
      width: maxX - minX,
      height: maxY - minY,
    );
    return Uint8List.fromList(img.encodeJpg(crop, quality: 92));
  }

  static Future<PerspectiveWarpResult?> warp({
    required Uint8List sourceBytes,
    required List<Offset> cornersNormalized,
  }) async {
    if (cornersNormalized.length != 4) return null;
    final decoded = img.decodeImage(sourceBytes);
    if (decoded == null) return null;
    final widthPx = decoded.width.toDouble();
    final heightPx = decoded.height.toDouble();
    final pixels = [
      for (final corner in cornersNormalized)
        Offset(corner.dx * widthPx, corner.dy * heightPx),
    ];
    final codec = await ui.instantiateImageCodec(sourceBytes);
    final frame = await codec.getNextFrame();
    final source = frame.image;
    try {
      final warped = await PerspectiveCropEngine.apply(source, pixels);
      if (warped == null) return null;
      final width = warped.width;
      final height = warped.height;
      final byteData = await warped.toByteData(format: ui.ImageByteFormat.png);
      warped.dispose();
      if (byteData == null) return null;
      return PerspectiveWarpResult(
        bytes: byteData.buffer.asUint8List(),
        width: width,
        height: height,
      );
    } finally {
      source.dispose();
    }
  }
}
