import 'package:flutter_test/flutter_test.dart';
import 'package:snapshots/data/store/record_store.dart';
import 'package:snapshots/domain/record/record_models.dart';
import 'package:snapshots/domain/record/record_revision.dart';

void main() {
  test('revisions expose activeFields and manual keys', () {
    const base = SnapshotRecord(
      id: 'x',
      time: RecordTime.justNow,
      fields: [
        RecordField(key: FieldKey.recognizedText, plain: 'engine'),
      ],
    );
    final withManual = base.withRevision(
      RecordRevision(
        source: RevisionSource.manual,
        at: DateTime(2020),
        fields: [
          const RecordField(key: FieldKey.recognizedText, plain: 'edited'),
        ],
        touchedKeys: {FieldKey.recognizedText},
      ),
    );
    expect(withManual.activeFields.first.plain, 'edited');
    expect(withManual.manualTouchedKeys, {FieldKey.recognizedText});
  });

  test('updateRecordField appends manual revision on saved record', () async {
    final base = SnapshotRecord(
      id: 'saved-1',
      time: RecordTime.justNow,
      fields: const [
        RecordField(key: FieldKey.recognizedText, plain: 'engine'),
      ],
      revisions: [
        RecordRevision(
          source: RevisionSource.engine,
          at: DateTime(2020),
          fields: const [
            RecordField(key: FieldKey.recognizedText, plain: 'engine'),
          ],
        ),
      ],
      savedAt: DateTime.utc(2020, 1, 1),
    );
    final store = RecordStore(withSampleData: false)..records = [base];
    await store.updateRecordField(
      recordId: 'saved-1',
      key: FieldKey.recognizedText,
      plain: 'edited',
    );
    expect(store.records.first.activeFields.first.plain, 'edited');
    expect(store.records.first.lastEngineRevision?.fields.first.plain, 'engine');
    expect(store.records.first.manualTouchedKeys, {FieldKey.recognizedText});
  });
}