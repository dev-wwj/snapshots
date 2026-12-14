import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:snapshots/recognition/ocr_document.dart';

void main() {
  test('无坐标时 hasGeometry 为 false', () {
    const doc = OcrDocument(lines: ['hello']);
    expect(doc.hasGeometry, isFalse);
  });

  test('有归一化框时 hasGeometry 为 true', () {
    const doc = OcrDocument(
      lines: ['hello'],
      detailedLines: [
        OcrLine(text: 'hello', box: Rect.fromLTWH(0.1, 0.2, 0.3, 0.1)),
      ],
    );
    expect(doc.hasGeometry, isTrue);
  });
}