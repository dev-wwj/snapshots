import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:snapshots/data/preview_transform.dart';
import 'package:snapshots/recognition/ocr_box_mapper.dart';

void main() {
  test('axis crop maps OCR box onto photo pixels', () {
    const quad = [
      Offset(0.2, 0.25),
      Offset(0.8, 0.2),
      Offset(0.75, 0.8),
      Offset(0.15, 0.7),
    ];
    const crop = Rect.fromLTRB(0.15, 0.2, 0.8, 0.8);
    const box = Rect.fromLTWH(0.5, 0.5, 0.4, 0.2);

    final preview = PreviewTransform()
      ..imageSize = const Size(400, 300)
      ..viewSize = const Size(200, 150);

    final corners = OcrBoxMapper.viewCorners(
      box: box,
      space: OcrImageSpace.axisAlignedCrop,
      preview: preview,
      imageQuad: quad,
      cropOnImage: crop,
    );
    expect(corners, isNotNull);
    expect(corners, hasLength(4));
  });

  test('full photo uses normalized box on original image', () {
    const box = Rect.fromLTWH(0.1, 0.2, 0.3, 0.1);
    final preview = PreviewTransform()
      ..imageSize = const Size(100, 100)
      ..viewSize = const Size(100, 100);

    final corners = OcrBoxMapper.viewCorners(
      box: box,
      space: OcrImageSpace.fullPhoto,
      preview: preview,
      imageQuad: const [],
    );
    expect(corners, isNotNull);
    expect(corners!.first.dx, closeTo(10, 0.01));
    expect(corners.first.dy, closeTo(20, 0.01));
  });
}