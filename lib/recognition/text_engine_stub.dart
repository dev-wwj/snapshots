import 'dart:typed_data';

import 'ocr_document.dart';
import 'text_engine.dart';

TextEngine createTextEngine() => const _UnusedEngine();

class _UnusedEngine extends TextEngine {
  const _UnusedEngine();

  @override
  Future<OcrDocument> recognize(Uint8List bytes) {
    throw const TextEngineException(
      'Text recognition is not available in the browser.',
    );
  }
}
