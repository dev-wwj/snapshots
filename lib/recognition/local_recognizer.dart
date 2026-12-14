import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../domain/capture/capture_frames.dart';
import '../domain/record/record_revision.dart';
import '../domain/record/record_models.dart';
import 'field_parser.dart';
import 'recognizer.dart';
import 'text_engine.dart';

/// Warp, OCR once, normalize fixed templates, parse, then append an engine revision.
class LocalRecognizer implements Recognizer {
  const LocalRecognizer(this.engine);

  final TextEngine engine;

  @override
  Future<SnapshotRecord> recognize({
    required String id,
    FrameTemplate? template,
    Uint8List? bytes,
    List<Offset>? cropCornersNormalized,
    Set<FieldKey> manualTouchedKeys = const {},
    List<RecordField>? previousActiveFields,
  }) async {
    if (bytes == null || bytes.isEmpty) {
      return FieldParser.empty(id: id, template: template);
    }
    try {
      final rawDocument = await engine.recognize(bytes);
      var record = FieldParser.parse(
        id: id,
        document: rawDocument,
        template: template,
      );
      record = _mergeManual(record, manualTouchedKeys, previousActiveFields);

      final revision = RecordRevision(
        source: RevisionSource.engine,
        at: DateTime.now(),
        fields: record.fields,
        ocrLines: List<String>.from(rawDocument.lines),
        detailedLines: rawDocument.detailedLines,
        cropCorners: cropCornersNormalized,
      );
      return record.withRevision(revision);
    } on TextEngineException {
      return FieldParser.unavailable(id: id, template: template);
    } catch (_) {
      return FieldParser.empty(id: id, template: template);
    }
  }

  static SnapshotRecord _mergeManual(
    SnapshotRecord record,
    Set<FieldKey> keys,
    List<RecordField>? previous,
  ) {
    if (keys.isEmpty || previous == null) return record;
    final prior = {for (final f in previous) f.key: f};
    final merged = <RecordField>[];
    for (final field in record.fields) {
      if (keys.contains(field.key) && prior.containsKey(field.key)) {
        merged.add(prior[field.key]!);
      } else {
        merged.add(field);
      }
    }
    for (final key in keys) {
      if (!merged.any((f) => f.key == key) && prior.containsKey(key)) {
        merged.add(prior[key]!);
      }
    }
    return SnapshotRecord(
      id: record.id,
      time: record.time,
      fields: merged,
      warning: record.warning,
      revisions: record.revisions,
      frameId: record.frameId,
    );
  }
}
