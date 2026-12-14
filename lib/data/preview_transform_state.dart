import 'dart:ui';

class PreviewTransformState {
  const PreviewTransformState({
    this.scale = 1,
    this.rotation = 0,
    this.pan = Offset.zero,
    this.imageSize = Size.zero,
    this.viewSize = Size.zero,
    this.locked = false,
  });

  final double scale;
  final double rotation;
  final Offset pan;
  final Size imageSize;
  final Size viewSize;
  final bool locked;

  PreviewTransformState copyWith({
    double? scale,
    double? rotation,
    Offset? pan,
    Size? imageSize,
    Size? viewSize,
    bool? locked,
  }) {
    return PreviewTransformState(
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      pan: pan ?? this.pan,
      imageSize: imageSize ?? this.imageSize,
      viewSize: viewSize ?? this.viewSize,
      locked: locked ?? this.locked,
    );
  }
}