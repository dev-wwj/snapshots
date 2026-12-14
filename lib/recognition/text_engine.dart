import 'dart:typed_data';

import 'ocr_document.dart';

/// Reads text from a photo. It does not know plates, certificates, or records.
abstract class TextEngine {
  const TextEngine();

  Future<OcrDocument> recognize(Uint8List bytes);
}

class TextEngineException implements Exception {
  const TextEngineException(this.message);

  final String message;
}
