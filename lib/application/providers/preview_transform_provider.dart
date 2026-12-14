import 'dart:ui';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:snapshots/domain/capture/crop_region.dart';
import 'package:snapshots/data/preview_transform.dart' as preview;
import 'package:snapshots/data/preview_transform_state.dart';

part 'preview_transform_provider.g.dart';

@Riverpod(keepAlive: true)
class PreviewTransform extends _$PreviewTransform {
  late preview.PreviewTransform _engine;

  preview.PreviewTransform get engine => _engine;

  void _sync() => state = _engine.toState();

  @override
  PreviewTransformState build() {
    _engine = preview.PreviewTransform(onChanged: _sync);
    return _engine.toState();
  }

  double get coverScale => _engine.coverScale;
  double get displayScale => _engine.displayScale;

  Offset viewToImage(Offset view) => _engine.viewToImage(view);

  Offset imageToView(Offset image) => _engine.imageToView(image);

  List<Offset> imageCorners(CropRegion viewCrop) =>
      _engine.imageCorners(viewCrop);

  void panBy(Offset delta) => _engine.panBy(delta);

  void zoomAround(double nextScale, Offset focal) =>
      _engine.zoomAround(nextScale, focal);

  void applyPinch({
    required double nextScale,
    required double nextRotation,
    required Offset focal,
  }) =>
      _engine.applyPinch(
        nextScale: nextScale,
        nextRotation: nextRotation,
        focal: focal,
      );

  void setViewSize(Size size) {
    if (_engine.viewSize == size) return;
    _engine.viewSize = size;
    _sync();
  }

  void setImageSize(Size size) {
    if (_engine.imageSize == size) return;
    _engine.imageSize = size;
    _sync();
  }

  void setLocked(bool value) {
    if (_engine.locked == value) return;
    _engine.locked = value;
    _sync();
  }

  void reset() => _engine.reset();
}