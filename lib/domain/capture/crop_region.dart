import 'dart:math' as math;
import 'dart:ui';

/// Four corners in image-normalized space (0…1): top-left, top-right, bottom-right, bottom-left.
class CropRegion {
  const CropRegion(this.corners);

  final List<Offset> corners;

  static const handleHit = 48.0;

  /// Normalized inset for the default crop window (larger for证件/资料).
  static double defaultFillForAspect(double aspect) {
    return aspect > 2.4 ? 0.72 : 0.88;
  }

  /// Centered rectangle for [aspect] (document width / height).
  ///
  /// Corners use view-normalized coordinates (x by view width, y by view
  /// height). Pass [viewAspect] = view width / height so the on-screen box
  /// matches the physical aspect.
  static CropRegion defaultForAspect(
    double aspect, {
    double? fill,
    double viewAspect = 1,
  }) {
    fill ??= defaultFillForAspect(aspect);
    final shapeAspect = aspect / viewAspect;
    final maxW = fill;
    var w = maxW;
    var h = w / shapeAspect;
    if (h > fill) {
      h = fill;
      w = h * shapeAspect;
    }
    final left = (1 - w) / 2;
    final top = (1 - h) / 2;
    return CropRegion([
      Offset(left, top),
      Offset(left + w, top),
      Offset(left + w, top + h),
      Offset(left, top + h),
    ]);
  }

  /// Whether [crop] equals [defaultForAspect] with default `viewAspect`.
  bool matchesStockDefault(double aspect, {double epsilon = 1e-4}) {
    return _near(defaultForAspect(aspect), epsilon);
  }

  bool _near(CropRegion other, double epsilon) {
    if (corners.length != other.corners.length) return false;
    for (var i = 0; i < corners.length; i++) {
      if ((corners[i] - other.corners[i]).distance > epsilon) return false;
    }
    return true;
  }

  List<Offset> toPixel(Size size) {
    return corners
        .map((c) => Offset(c.dx * size.width, c.dy * size.height))
        .toList(growable: false);
  }

  static List<Offset> fromPixel(List<Offset> pixel, Size size) {
    if (size.width <= 0 || size.height <= 0) return pixel;
    return pixel
        .map((p) => Offset(p.dx / size.width, p.dy / size.height))
        .toList(growable: false);
  }

  CropRegion withCorner(int index, Offset normalized) {
    final next = [...corners];
    next[index] = Offset(
      normalized.dx.clamp(0.0, 1.0),
      normalized.dy.clamp(0.0, 1.0),
    );
    return CropRegion(next);
  }

  bool get isConvex {
    double cross(int i) {
      final a = corners[i];
      final b = corners[(i + 1) % 4];
      final c = corners[(i + 2) % 4];
      return (b.dx - a.dx) * (c.dy - b.dy) - (b.dy - a.dy) * (c.dx - b.dx);
    }

    final signs = [cross(0), cross(1), cross(2), cross(3)];
    final pos = signs.where((s) => s > 0).length;
    final neg = signs.where((s) => s < 0).length;
    return pos == 0 || neg == 0;
  }

  /// Smallest interior angle in degrees (sharp perspective hint).
  double minInteriorAngleDegrees(Size size) {
    final px = toPixel(size);
    var minDeg = 180.0;
    for (var i = 0; i < 4; i++) {
      final prev = px[(i + 3) % 4];
      final cur = px[i];
      final next = px[(i + 1) % 4];
      final v1 = prev - cur;
      final v2 = next - cur;
      final dot = v1.dx * v2.dx + v1.dy * v2.dy;
      final len = v1.distance * v2.distance;
      if (len == 0) continue;
      final cos = (dot / len).clamp(-1.0, 1.0);
      final deg = math.acos(cos) * 180 / math.pi;
      if (deg < minDeg) minDeg = deg;
    }
    return minDeg;
  }

  double minEdgePixels(Size size) {
    final px = toPixel(size);
    final lengths = <double>[
      (px[0] - px[1]).distance,
      (px[1] - px[2]).distance,
      (px[2] - px[3]).distance,
      (px[3] - px[0]).distance,
    ];
    lengths.sort();
    return lengths.first;
  }
}
