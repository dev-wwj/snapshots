import 'dart:math' as math;
import 'dart:ui';

import '../data/preview_transform.dart';
import '../domain/capture/ocr_image_space.dart';
import 'quad_map.dart';

export '../domain/capture/ocr_image_space.dart';

abstract final class OcrBoxMapper {
  /// Axis-aligned bounds of [quad] on the original photo (0–1).
  static Rect? axisCropOnImage(List<Offset> quad) {
    if (quad.length != 4) return null;
    var minX = 1.0;
    var minY = 1.0;
    var maxX = 0.0;
    var maxY = 0.0;
    for (final point in quad) {
      minX = math.min(minX, point.dx);
      minY = math.min(minY, point.dy);
      maxX = math.max(maxX, point.dx);
      maxY = math.max(maxY, point.dy);
    }
    if (maxX <= minX || maxY <= minY) return null;
    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }

  /// Maps a normalized OCR rect to view-space quad corners.
  static List<Offset>? viewCorners({
    required Rect box,
    required OcrImageSpace space,
    required PreviewTransform preview,
    required List<Offset> imageQuad,
    Rect? cropOnImage,
  }) {
    final w = preview.imageSize.width;
    final h = preview.imageSize.height;
    if (w <= 0 || h <= 0 || box.width <= 0 || box.height <= 0) return null;

    final List<Offset> imagePixels;
    switch (space) {
      case OcrImageSpace.warpedQuad:
        if (imageQuad.length != 4) return null;
        return [
          box.topLeft,
          box.topRight,
          box.bottomRight,
          box.bottomLeft,
        ]
            .map((unit) {
              final onPhoto = QuadMap.unitToQuad(unit, imageQuad);
              return preview.imageToView(
                Offset(onPhoto.dx * w, onPhoto.dy * h),
              );
            })
            .toList(growable: false);
      case OcrImageSpace.axisAlignedCrop:
        final crop = cropOnImage ?? axisCropOnImage(imageQuad);
        if (crop == null) return null;
        final onPhoto = Rect.fromLTWH(
          crop.left + box.left * crop.width,
          crop.top + box.top * crop.height,
          box.width * crop.width,
          box.height * crop.height,
        );
        imagePixels = _cornersOnPhotoPixels(onPhoto, w, h);
      case OcrImageSpace.fullPhoto:
        imagePixels = _cornersOnPhotoPixels(box, w, h);
    }
    return imagePixels.map(preview.imageToView).toList(growable: false);
  }

  static List<Offset> _cornersOnPhotoPixels(Rect norm, double w, double h) {
    return [
      Offset(norm.left * w, norm.top * h),
      Offset(norm.right * w, norm.top * h),
      Offset(norm.right * w, norm.bottom * h),
      Offset(norm.left * w, norm.bottom * h),
    ];
  }
}