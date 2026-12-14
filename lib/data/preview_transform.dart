import 'dart:math' as math;
import 'dart:ui';

import '../domain/capture/crop_region.dart';
import 'preview_transform_state.dart';

/// Maps the fixed on-screen frame to the original photo.
///
/// The photo is cover-fitted, then scaled, rotated, and panned. The frame stays
/// in view coordinates. [locked] freezes gestures after recognition starts.
class PreviewTransform {
  PreviewTransform({this.onChanged});

  static const double minScale = 0.4;
  static const double maxScale = 4.0;

  final VoidCallback? onChanged;

  void _notify() => onChanged?.call();

  double scale = 1;
  double rotation = 0;
  Offset pan = Offset.zero;
  Size imageSize = Size.zero;
  Size viewSize = Size.zero;
  bool locked = false;

  double get coverScale {
    if (imageSize.width <= 0 ||
        imageSize.height <= 0 ||
        viewSize.width <= 0 ||
        viewSize.height <= 0) {
      return 1;
    }
    return math.max(
      viewSize.width / imageSize.width,
      viewSize.height / imageSize.height,
    );
  }

  double get displayScale => coverScale * scale;

  Offset get _viewCenter =>
      Offset(viewSize.width / 2, viewSize.height / 2) + pan;

  Offset viewToImage(Offset view) {
    final s = displayScale;
    if (s == 0) return Offset.zero;
    var relative = view - _viewCenter;
    relative = _rotate(relative, -rotation);
    return Offset(
      relative.dx / s + imageSize.width / 2,
      relative.dy / s + imageSize.height / 2,
    );
  }

  Offset imageToView(Offset image) {
    final s = displayScale;
    final local = Offset(
      (image.dx - imageSize.width / 2) * s,
      (image.dy - imageSize.height / 2) * s,
    );
    return _rotate(local, rotation) + _viewCenter;
  }

  /// View-space frame corners as normalized points on the original photo.
  List<Offset> imageCorners(CropRegion viewCrop) {
    if (imageSize.width <= 0 ||
        imageSize.height <= 0 ||
        viewSize.width <= 0 ||
        viewSize.height <= 0) {
      return const [];
    }
    return viewCrop.toPixel(viewSize).map((point) {
      final image = viewToImage(point);
      return Offset(
        (image.dx / imageSize.width).clamp(0.0, 1.0),
        (image.dy / imageSize.height).clamp(0.0, 1.0),
      );
    }).toList(growable: false);
  }

  void panBy(Offset delta) {
    if (locked) return;
    pan = clampPan(pan + delta);
    _notify();
  }

  void zoomAround(double nextScale, Offset focal) {
    applyPinch(
      nextScale: nextScale,
      nextRotation: rotation,
      focal: focal,
    );
  }

  void applyPinch({
    required double nextScale,
    required double nextRotation,
    required Offset focal,
  }) {
    if (locked) return;
    final image = viewToImage(focal);
    scale = nextScale.clamp(minScale, maxScale);
    rotation = _normalizeAngle(nextRotation);
    final s = displayScale;
    final viewCenter = Offset(viewSize.width / 2, viewSize.height / 2);
    final local = Offset(
      (image.dx - imageSize.width / 2) * s,
      (image.dy - imageSize.height / 2) * s,
    );
    pan = clampPan(
      focal - viewCenter - _rotate(local, rotation),
    );
    _notify();
  }

  Offset clampPan(Offset value) {
    if (imageSize.width <= 0 ||
        imageSize.height <= 0 ||
        viewSize.width <= 0 ||
        viewSize.height <= 0) {
      return value;
    }

    final saved = pan;
    pan = Offset.zero;
    final bounds = _imageBoundsInView();
    pan = saved;

    final aabbW = bounds.width;
    final aabbH = bounds.height;
    final slackX = (aabbW - viewSize.width).abs() / 2;
    final slackY = (aabbH - viewSize.height).abs() / 2;

    var dx = value.dx;
    var dy = value.dy;
    if (aabbW >= viewSize.width) {
      final low = viewSize.width - bounds.right;
      final high = -bounds.left;
      dx = dx.clamp(math.min(low, high), math.max(low, high));
    } else {
      dx = dx.clamp(-slackX, slackX);
    }
    if (aabbH >= viewSize.height) {
      final low = viewSize.height - bounds.bottom;
      final high = -bounds.top;
      dy = dy.clamp(math.min(low, high), math.max(low, high));
    } else {
      dy = dy.clamp(-slackY, slackY);
    }
    return Offset(dx, dy);
  }

  Rect _imageBoundsInView() {
    final corners = [
      Offset.zero,
      Offset(imageSize.width, 0),
      Offset(imageSize.width, imageSize.height),
      Offset(0, imageSize.height),
    ];
    var minX = double.infinity;
    var minY = double.infinity;
    var maxX = double.negativeInfinity;
    var maxY = double.negativeInfinity;
    for (final corner in corners) {
      final view = imageToView(corner);
      minX = math.min(minX, view.dx);
      minY = math.min(minY, view.dy);
      maxX = math.max(maxX, view.dx);
      maxY = math.max(maxY, view.dy);
    }
    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }

  void reset() {
    scale = 1;
    rotation = 0;
    pan = Offset.zero;
    imageSize = Size.zero;
    locked = false;
    _notify();
  }

  PreviewTransformState toState() {
    return PreviewTransformState(
      scale: scale,
      rotation: rotation,
      pan: pan,
      imageSize: imageSize,
      viewSize: viewSize,
      locked: locked,
    );
  }

  static Offset _rotate(Offset vector, double angle) {
    if (angle == 0) return vector;
    final cos = math.cos(angle);
    final sin = math.sin(angle);
    return Offset(
      vector.dx * cos - vector.dy * sin,
      vector.dx * sin + vector.dy * cos,
    );
  }

  static double _normalizeAngle(double angle) {
    var value = angle;
    while (value > math.pi) {
      value -= 2 * math.pi;
    }
    while (value < -math.pi) {
      value += 2 * math.pi;
    }
    return value;
  }
}