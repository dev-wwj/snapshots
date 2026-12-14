import 'package:flutter_test/flutter_test.dart';
import 'package:snapshots/domain/capture/capture_frames.dart';
import 'package:snapshots/recognition/confusable_normalize.dart';
import 'package:snapshots/recognition/ocr_document.dart';

void main() {
  test('plate letter slot maps 0 to D not O', () {
    final doc = ConfusableNormalize.forTemplate(
      FrameTemplate.blue,
      const OcrDocument(lines: ['京0A3456']),
    );
    expect(doc.text, contains('京DA'));
    expect(doc.text, isNot(contains('O')));
  });

  test('file group leaves text unchanged', () {
    const raw = 'Room 101 with O and 0';
    final doc = ConfusableNormalize.forTemplate(
      FrameTemplate.a4,
      const OcrDocument(lines: [raw]),
    );
    expect(doc.text, raw);
  });

  test('bank card is not rewritten like an identity number', () {
    const raw = 'B6217000012345678';
    final doc = ConfusableNormalize.forTemplate(
      FrameTemplate.bank,
      const OcrDocument(lines: [raw]),
    );
    expect(doc.text, raw);
  });
}
