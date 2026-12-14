import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../domain/record/record_models.dart';
import '../domain/capture/capture_frames.dart';
import '../domain/record/record_revision.dart';

/// Turns a captured photo into the fields shown on the result page.
abstract class Recognizer {
  const Recognizer();

  Future<SnapshotRecord> recognize({
    required String id,
    FrameTemplate? template,
    Uint8List? bytes,
    List<Offset>? cropCornersNormalized,
    Set<FieldKey> manualTouchedKeys = const {},
    List<RecordField>? previousActiveFields,
  });
}

/// Fixed sample used by tests and the web build.
class MockRecognizer implements Recognizer {
  const MockRecognizer();

  @override
  Future<SnapshotRecord> recognize({
    required String id,
    FrameTemplate? template,
    Uint8List? bytes,
    List<Offset>? cropCornersNormalized,
    Set<FieldKey> manualTouchedKeys = const {},
    List<RecordField>? previousActiveFields,
  }) async {
    final record = SnapshotRecord.recognized(
      template: template ?? FrameTemplate.a4,
      id: id,
    );
    final revision = RecordRevision(
      source: RevisionSource.engine,
      at: DateTime.now(),
      fields: record.fields,
      cropCorners: cropCornersNormalized,
    );
    return record.withRevision(revision);
  }
}
