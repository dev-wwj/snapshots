import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:snapshots/domain/capture/crop_region.dart';
import 'package:snapshots/data/preview_transform.dart';
import 'package:snapshots/recognition/quad_map.dart';

void main() {
  test('cover 后画面中心对应原图中心，平移后跟着变', () {
    final preview = PreviewTransform()
      ..imageSize = const Size(200, 100)
      ..viewSize = const Size(100, 100);
    final center = preview.viewToImage(const Offset(50, 50));
    expect(center.dx, closeTo(100, 0.01));
    expect(center.dy, closeTo(50, 0.01));

    preview.panBy(const Offset(10, 0));
    final shifted = preview.viewToImage(const Offset(50, 50));
    expect(shifted.dx, closeTo(90, 0.01));
    expect(shifted.dy, closeTo(50, 0.01));
  });

  test('画面四角换成原图坐标并保留平移缩放', () {
    final preview = PreviewTransform()
      ..imageSize = const Size(200, 100)
      ..viewSize = const Size(100, 100);
    preview.zoomAround(2, const Offset(50, 50));
    final corners = preview.imageCorners(
      const CropRegion([
        Offset(0, 0),
        Offset(1, 0),
        Offset(1, 1),
        Offset(0, 1),
      ]),
    );
    expect(corners, hasLength(4));
    expect(corners[0].dx, inInclusiveRange(0, 1));
    expect(corners[2].dx, greaterThan(corners[0].dx));
    expect(corners[2].dy, greaterThan(corners[0].dy));
  });

  test('识别开始后不再接受平移和缩放', () {
    final preview = PreviewTransform()
      ..imageSize = const Size(200, 100)
      ..viewSize = const Size(100, 100)
      ..locked = true;
    preview.panBy(const Offset(20, 0));
    preview.zoomAround(3, const Offset(40, 40));
    preview.applyPinch(
      nextScale: 0.5,
      nextRotation: 0.5,
      focal: const Offset(40, 40),
    );
    expect(preview.pan, Offset.zero);
    expect(preview.scale, 1);
    expect(preview.rotation, 0);
  });

  test('scale 可小于 1', () {
    final preview = PreviewTransform()
      ..imageSize = const Size(200, 100)
      ..viewSize = const Size(100, 100);
    preview.zoomAround(0.5, const Offset(50, 50));
    expect(preview.scale, 0.5);
    expect(preview.displayScale, lessThan(preview.coverScale));
  });

  test('旋转后 view 与 image 坐标可往返', () {
    final preview = PreviewTransform()
      ..imageSize = const Size(200, 100)
      ..viewSize = const Size(100, 100);
    preview.applyPinch(
      nextScale: 1.2,
      nextRotation: 0.4,
      focal: const Offset(50, 50),
    );
    const sample = Offset(30, 70);
    final round = preview.imageToView(preview.viewToImage(sample));
    expect(round.dx, closeTo(sample.dx, 0.01));
    expect(round.dy, closeTo(sample.dy, 0.01));
  });

  test('缩小后可以平移', () {
    final preview = PreviewTransform()
      ..imageSize = const Size(200, 100)
      ..viewSize = const Size(100, 100);
    preview.zoomAround(0.5, const Offset(50, 50));
    preview.panBy(const Offset(0, 12));
    expect(preview.pan.dy, isNot(0));
  });

  test('旋转时 imageCorners 落在归一化范围内', () {
    final preview = PreviewTransform()
      ..imageSize = const Size(200, 100)
      ..viewSize = const Size(100, 100);
    preview.applyPinch(
      nextScale: 0.9,
      nextRotation: 0.25,
      focal: const Offset(50, 50),
    );
    final corners = preview.imageCorners(
      const CropRegion([
        Offset(0.1, 0.1),
        Offset(0.9, 0.1),
        Offset(0.9, 0.9),
        Offset(0.1, 0.9),
      ]),
    );
    for (final corner in corners) {
      expect(corner.dx, inInclusiveRange(0, 1));
      expect(corner.dy, inInclusiveRange(0, 1));
    }
  });

  test('矩形上的文字框映回原图后仍落在选择四角内', () {
    const quad = [
      Offset(0.2, 0.25),
      Offset(0.8, 0.2),
      Offset(0.75, 0.8),
      Offset(0.15, 0.7),
    ];
    final corners = [
      Offset.zero,
      const Offset(1, 0),
      const Offset(1, 1),
      const Offset(0, 1),
    ];
    for (var i = 0; i < corners.length; i++) {
      final mapped = QuadMap.unitToQuad(corners[i], quad);
      expect(mapped.dx, closeTo(quad[i].dx, 1e-9));
      expect(mapped.dy, closeTo(quad[i].dy, 1e-9));
    }

    const box = Rect.fromLTWH(0.25, 0.25, 0.5, 0.5);
    final mapped = [
      box.topLeft,
      box.topRight,
      box.bottomRight,
      box.bottomLeft,
    ].map((point) => QuadMap.unitToQuad(point, quad));
    for (final point in mapped) {
      expect(point.dx, inInclusiveRange(0.15, 0.8));
      expect(point.dy, inInclusiveRange(0.2, 0.8));
    }
  });
}
