import '../capture/capture_frames.dart';
import '../capture/template_slots.dart';
import 'field_key.dart';
import 'record_field.dart';
import 'record_revision.dart';

class SnapshotRecord {
  const SnapshotRecord({
    required this.id,
    required this.time,
    required this.fields,
    this.warning = false,
    this.revisions = const [],
    this.savedAt,
    this.frameId,
    this.originalRelPath,
    this.cropRelPath,
    this.cropCornersJson,
  });

  final String id;
  final RecordTime time;
  final List<RecordField> fields;
  final bool warning;
  final List<RecordRevision> revisions;
  final DateTime? savedAt;
  final String? frameId;
  final String? originalRelPath;
  final String? cropRelPath;
  final String? cropCornersJson;

  List<RecordField> get activeFields =>
      revisions.isNotEmpty ? revisions.last.fields : fields;

  Set<FieldKey> get manualTouchedKeys {
    final keys = <FieldKey>{};
    for (final rev in revisions) {
      if (rev.source == RevisionSource.manual) {
        keys.addAll(rev.touchedKeys ?? {});
      }
    }
    return keys;
  }

  RecordRevision? get lastEngineRevision {
    for (var i = revisions.length - 1; i >= 0; i--) {
      if (revisions[i].source == RevisionSource.engine) return revisions[i];
    }
    return null;
  }

  SnapshotRecord withRevision(RecordRevision revision) {
    return SnapshotRecord(
      id: id,
      time: time,
      fields: revision.fields,
      warning: warning,
      revisions: [...revisions, revision],
      savedAt: savedAt,
      frameId: frameId,
      originalRelPath: originalRelPath,
      cropRelPath: cropRelPath,
      cropCornersJson: cropCornersJson,
    );
  }

  FrameTemplate? get template =>
      frameId == null ? null : FrameTemplate.byId(frameId!);

  FrameGroup? get group => template?.group;

  String summary(bool mask) {
    if (group == FrameGroup.certificate) {
      for (final field in activeFields) {
        if (field.key == FieldKey.name) return field.display(mask);
      }
    }
    return activeFields.isEmpty ? '' : activeFields.first.display(mask);
  }

  /// 列表/卡片单行摘要：有模版时取首个模版字段（如身份证姓名）。
  /// 证件照等不识别的框没有内容行。
  String tileSummary(bool mask) {
    if (group != null && !group!.supportsOcr) return '';
    final frame = frameId;
    if (frame != null) {
      final slots = templateSlotsForFrame(frame);
      if (slots.isNotEmpty) {
        final key = slots.first.key;
        for (final field in activeFields) {
          if (field.key == key) return field.display(mask);
        }
      }
    }
    return summary(mask);
  }

  factory SnapshotRecord.recognized({
    required FrameTemplate template,
    required String id,
  }) {
    return switch (template.group) {
      FrameGroup.plate => SnapshotRecord(
        id: id,
        frameId: template.id,
        time: RecordTime.justNow,
        warning: true,
        fields: const [
          RecordField(key: FieldKey.plateNumber, plain: '京A·12345'),
          RecordField(
            key: FieldKey.plateColor,
            plain: '蓝牌',
            value: FieldValue.bluePlate,
          ),
        ],
      ),
      FrameGroup.certificate => SnapshotRecord(
        id: id,
        frameId: template.id,
        time: RecordTime.justNow,
        warning: true,
        fields: const [
          RecordField(
            key: FieldKey.name,
            plain: '张三',
            masked: '张三',
            maskBadge: true,
          ),
          RecordField(
            key: FieldKey.idNumber,
            plain: '110101199001011234',
            masked: '1101••••••••1234',
            maskBadge: true,
          ),
          RecordField(key: FieldKey.address, plain: '北京市朝阳区'),
        ],
      ),
      _ => SnapshotRecord(
        id: id,
        frameId: template.id,
        time: RecordTime.justNow,
        warning: true,
        fields: const [
          RecordField(key: FieldKey.recognizedText, plain: '会议室门牌'),
          RecordField(
            key: FieldKey.note,
            plain: '请核对原文',
            value: FieldValue.checkOriginal,
          ),
        ],
      ),
    };
  }
}