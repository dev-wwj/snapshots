import '../domain/capture/capture_frames.dart';
import 'ocr_document.dart';

class ConfusableNormalize {
  const ConfusableNormalize._();

  /// Plate templates only. Identity numbers are normalized inside the slot
  /// that owns them, so a bank card is not rewritten like an ID number.
  static OcrDocument forTemplate(FrameTemplate? template, OcrDocument document) {
    if (template == null || template.group != FrameGroup.plate) {
      return document;
    }
    final lines = document.lines
        .map(_normalizePlateLine)
        .toList(growable: false);
    final detailed = document.detailedLines
        ?.map(
          (line) => OcrLine(text: _normalizePlateLine(line.text), box: line.box),
        )
        .toList(growable: false);
    return OcrDocument(lines: lines, detailedLines: detailed);
  }

  static final plateSeparators = RegExp(r'[\s·•.\-:：]');

  static String compactPlate(String text) => _normalizePlateLine(text);

  static String _normalizePlateLine(String line) {
    final compact = line.replaceAll(plateSeparators, '').toUpperCase();
    if (compact.isEmpty) return line;

    final buffer = StringBuffer();
    for (var i = 0; i < compact.length; i++) {
      final ch = compact[i];
      if (i == 0 && _isProvinceHan(ch)) {
        buffer.write(ch);
        continue;
      }
      if (i == 1) {
        buffer.write(_plateLetterSlot(ch));
      } else {
        buffer.write(_plateBodySlot(ch));
      }
    }
    return buffer.toString();
  }

  static bool _isProvinceHan(String ch) {
    return RegExp(r'[\u4e00-\u9fff]').hasMatch(ch);
  }

  static String _plateLetterSlot(String ch) {
    return switch (ch) {
      '0' => 'D',
      '1' => '1',
      '8' => 'B',
      '5' => 'S',
      '2' => 'Z',
      '6' => 'G',
      _ => ch,
    };
  }

  static String _plateBodySlot(String ch) {
    if (RegExp(r'[A-HJ-NP-Z]').hasMatch(ch)) {
      return _plateLetterSlot(ch);
    }
    return switch (ch) {
      'O' || 'D' || 'Q' => '0',
      'I' || 'L' => '1',
      'Z' => '2',
      'S' => '5',
      'G' => '6',
      'B' => '8',
      _ => ch,
    };
  }
}
