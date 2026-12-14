import 'dart:io';

import 'package:flutter/services.dart';

import 'ocr_document.dart';
import 'text_engine.dart';

TextEngine createTextEngine() {
  if (Platform.isLinux) return const TesseractTextEngine();
  if (Platform.isAndroid ||
      Platform.isIOS ||
      Platform.isMacOS ||
      Platform.isWindows) {
    return const ChannelTextEngine();
  }
  return const UnavailableTextEngine();
}

class ChannelTextEngine extends TextEngine {
  const ChannelTextEngine();

  static const _channel = MethodChannel('snapshots/text');

  @override
  Future<OcrDocument> recognize(Uint8List bytes) async {
    try {
      final raw = await _channel.invokeMethod<List<dynamic>>(
        'recognize',
        bytes,
      );
      return _document(raw);
    } on PlatformException catch (error) {
      throw TextEngineException(error.message ?? error.code);
    }
  }
}

OcrDocument _document(List<dynamic>? raw) {
  if (raw == null || raw.isEmpty) {
    return const OcrDocument(lines: []);
  }
  final lines = <String>[];
  final detailed = <OcrLine>[];
  for (final item in raw) {
    if (item is Map) {
      final text = '${item['text'] ?? ''}';
      lines.add(text);
      final left = (item['left'] as num?)?.toDouble();
      final top = (item['top'] as num?)?.toDouble();
      final width = (item['width'] as num?)?.toDouble();
      final height = (item['height'] as num?)?.toDouble();
      detailed.add(
        OcrLine(
          text: text,
          box: left == null || top == null || width == null || height == null
              ? null
              : Rect.fromLTWH(left, top, width, height),
        ),
      );
    } else {
      final text = '$item';
      lines.add(text);
      detailed.add(OcrLine(text: text));
    }
  }
  return OcrDocument(lines: lines, detailedLines: detailed);
}

class TesseractTextEngine extends TextEngine {
  const TesseractTextEngine();

  @override
  Future<OcrDocument> recognize(Uint8List bytes) async {
    final file = File(
      '${Directory.systemTemp.path}/snapshots-ocr-${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    try {
      await file.writeAsBytes(bytes, flush: true);
      final result = await Process.run('tesseract', [
        file.path,
        'stdout',
        '-l',
        'chi_sim+eng',
      ]);
      if (result.exitCode != 0) {
        final detail = '${result.stderr}'.trim();
        throw TextEngineException(detail.isEmpty ? 'tesseract failed' : detail);
      }
      return OcrDocument(lines: '${result.stdout}'.split(RegExp(r'\r?\n')));
    } on TextEngineException {
      rethrow;
    } on ProcessException catch (error) {
      throw TextEngineException(error.message);
    } finally {
      if (file.existsSync()) {
        file.deleteSync();
      }
    }
  }
}

class UnavailableTextEngine extends TextEngine {
  const UnavailableTextEngine();

  @override
  Future<OcrDocument> recognize(Uint8List bytes) {
    throw const TextEngineException(
      'Text recognition is not available on this platform.',
    );
  }
}
