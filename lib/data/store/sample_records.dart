import '../../domain/record/record_models.dart';

final List<SnapshotRecord> sampleRecords = [
  const SnapshotRecord(
    id: 'id-zhang',
    frameId: 'id-card',
    time: RecordTime.todayMorning,
    fields: [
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
  const SnapshotRecord(
    id: 'plate-jing',
    frameId: 'blue',
    time: RecordTime.yesterdayEvening,
    fields: [RecordField(key: FieldKey.plateNumber, plain: '京A·12345')],
  ),
  const SnapshotRecord(
    id: 'text-room',
    frameId: 'a4',
    time: RecordTime.july18,
    fields: [RecordField(key: FieldKey.recognizedText, plain: '会议室门牌')],
  ),
];