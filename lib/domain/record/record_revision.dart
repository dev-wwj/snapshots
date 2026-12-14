import 'dart:ui';

import '../../recognition/ocr_document.dart';
import 'field_key.dart';
import 'record_field.dart';

enum RevisionSource { engine, reframe, manual }

class RecordRevision {
  const RecordRevision({
    required this.source,
    required this.at,
    required this.fields,
    this.ocrLines,
    this.detailedLines,
    this.cropCorners,
    this.touchedKeys,
    this.warpShortSidePx,
  });

  final RevisionSource source;
  final DateTime at;
  final List<RecordField> fields;
  final List<String>? ocrLines;
  final List<OcrLine>? detailedLines;
  final List<Offset>? cropCorners;
  final Set<FieldKey>? touchedKeys;
  final int? warpShortSidePx;
}