import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snapshots/data/persistence/record_codec.dart';
import 'package:snapshots/data/persistence/record_repository.dart';
import 'package:snapshots/data/persistence/user_prefs_store.dart';
import 'package:snapshots/data/persistence/storage_paths.dart';
import 'package:snapshots/data/store/record_store.dart';
import 'package:snapshots/domain/record/record_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('RecordCodec round trip', () {
    const record = SnapshotRecord(
      id: 'r1',
      time: RecordTime.justNow,
      fields: [RecordField(key: FieldKey.recognizedText, plain: 'hello')],
      savedAt: null,
      frameId: 'a4',
      originalRelPath: 'records/r1/original.jpg',
      cropRelPath: 'records/r1/crop.jpg',
    );
    final back = RecordCodec.recordFromMap(RecordCodec.recordToMap(record));
    expect(back.id, record.id);
    expect(back.originalRelPath, record.originalRelPath);
    expect(back.activeFields.single.plain, 'hello');
    expect(back.frameId, 'a4');
  });

  test('legacy kind without frameId maps to the group default template', () {
    final idCard = RecordCodec.recordFromMap({
      'id': 'old-id',
      'kind': 'idCard',
      'time': 'justNow',
      'fields': <Object?>[],
    });
    final plate = RecordCodec.recordFromMap({
      'id': 'old-plate',
      'kind': 'plate',
      'time': 'justNow',
      'fields': <Object?>[],
    });
    final text = RecordCodec.recordFromMap({
      'id': 'old-text',
      'kind': 'text',
      'time': 'justNow',
      'fields': <Object?>[],
    });
    expect(idCard.frameId, 'id-card');
    expect(plate.frameId, 'blue');
    expect(text.frameId, isNull);
    expect(RecordCodec.recordToMap(idCard).containsKey('kind'), isFalse);
  });

  test('persist record writes files and sembast', () async {
    SharedPreferences.setMockInitialValues({});
    final root = await Directory.systemTemp.createTemp('snapshots_persist');
    try {
      final prefs = await UserPrefsStore.open();
      final repo = await RecordRepository.openAtRoot(root.path, prefs: prefs);
      final record = SnapshotRecord(
        id: 'save-1',
        time: RecordTime.justNow,
        fields: const [
          RecordField(key: FieldKey.plateNumber, plain: '京A·12345'),
        ],
        savedAt: DateTime.utc(2026, 1, 2),
        frameId: 'blue',
        originalRelPath: originalRelPath('save-1'),
        cropRelPath: cropRelPath('save-1'),
      );
      final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0x00]);
      await repo.persistSavedRecord(
        record: record,
        originalBytes: bytes,
        cropBytes: bytes,
      );
      final loaded = await repo.loadAndReconcileRecords();
      expect(loaded, hasLength(1));
      expect(
        File(repo.files.absolutePath(loaded.single.cropRelPath!)).existsSync(),
        isTrue,
      );
      await repo.deleteRecord('save-1');
      expect(await repo.loadAndReconcileRecords(), isEmpty);
      expect(Directory('${root.path}/records/save-1').existsSync(), isFalse);
      await repo.close();
    } finally {
      await root.delete(recursive: true);
    }
  });
}