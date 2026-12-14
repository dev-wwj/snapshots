import 'package:flutter_test/flutter_test.dart';
import 'package:snapshots/domain/capture/capture_frames.dart';
import 'package:snapshots/domain/record/record_models.dart';

void main() {
  test('身份证摘要仅姓名', () {
    const record = SnapshotRecord(
      id: '1',
      time: RecordTime.justNow,
      fields: [
        RecordField(key: FieldKey.name, plain: '张三', masked: '张*'),
        RecordField(
          key: FieldKey.idNumber,
          plain: '110101199001011234',
          masked: '1101********1234',
        ),
      ],
      frameId: 'id-card',
    );
    expect(record.summary(false), '张三');
    expect(record.summary(true), '张*');
    expect(record.tileSummary(false), '张三');
    expect(record.tileSummary(true), '张*');
  });

  test('车牌 tileSummary 为号牌', () {
    const record = SnapshotRecord(
      id: '2',
      time: RecordTime.justNow,
      fields: [
        RecordField(key: FieldKey.plateNumber, plain: '京A·12345'),
      ],
      frameId: 'blue',
    );
    expect(record.tileSummary(false), '京A·12345');
  });

  test('证件照没有内容摘要', () {
    const record = SnapshotRecord(
      id: '3',
      time: RecordTime.justNow,
      fields: const [],
      frameId: 'photo',
    );
    expect(record.group, FrameGroup.portrait);
    expect(record.tileSummary(false), isEmpty);
  });
}