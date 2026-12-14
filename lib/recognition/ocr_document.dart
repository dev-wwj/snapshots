import 'dart:ui';

/// One OCR line with optional normalized bounds in the warped image.
class OcrLine {
  const OcrLine({required this.text, this.box});

  final String text;
  final Rect? box;
}

/// Plain text returned by a platform engine. It has no business fields.
class OcrDocument {
  const OcrDocument({required this.lines, this.detailedLines});

  final List<String> lines;
  final List<OcrLine>? detailedLines;

  bool get hasGeometry =>
      detailedLines?.any((line) => line.box != null) ?? false;

  String get text {
    return lines
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .join('\n');
  }

  bool get isEmpty => text.isEmpty;
}
