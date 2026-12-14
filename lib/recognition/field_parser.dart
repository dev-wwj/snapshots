import '../domain/capture/capture_frames.dart';
import '../domain/record/record_models.dart';
import 'ocr_document.dart';
import 'template_proof.dart';

/// Turns one OCR document into the fields the current template expects.
class FieldParser {
  const FieldParser._();

  static SnapshotRecord parse({
    required String id,
    required OcrDocument document,
    FrameTemplate? template,
  }) {
    if (document.isEmpty) return empty(id: id, template: template);
    return TemplateProof.parse(template: template, id: id, document: document);
  }

  static SnapshotRecord empty({required String id, FrameTemplate? template}) {
    return _warning(id, template, FieldValue.checkOriginal, '请核对原文');
  }

  static SnapshotRecord unavailable({required String id, FrameTemplate? template}) {
    return _warning(
      id,
      template,
      FieldValue.ocrUnavailable,
      '这台设备还不能识别文字。请安装系统的简体中文识别组件。',
    );
  }

  static SnapshotRecord _warning(
    String id,
    FrameTemplate? template,
    FieldValue note,
    String plain,
  ) {
    return SnapshotRecord(
      id: id,
      time: RecordTime.justNow,
      frameId: template?.id,
      fields: [RecordField(key: FieldKey.note, plain: plain, value: note)],
      warning: true,
    );
  }
}
