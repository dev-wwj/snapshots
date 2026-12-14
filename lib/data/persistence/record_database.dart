import 'package:sembast/sembast.dart';

import '../../domain/record/record_models.dart';
import 'record_codec.dart';

class RecordDatabase {
  RecordDatabase(this._db);

  final Database _db;

  final StoreRef<String, Map<String, Object?>> _store =
      stringMapStoreFactory.store('records_v1');

  Future<List<SnapshotRecord>> loadAll() async {
    final snapshots = await _store.find(_db);
    final records =
        snapshots.map((s) => RecordCodec.recordFromMap(s.value)).toList();
    records.sort((a, b) {
      final aMs = a.savedAt?.millisecondsSinceEpoch ?? 0;
      final bMs = b.savedAt?.millisecondsSinceEpoch ?? 0;
      return bMs.compareTo(aMs);
    });
    return records;
  }

  Future<void> put(SnapshotRecord record) async {
    await _store.record(record.id).put(_db, RecordCodec.recordToMap(record));
  }

  Future<void> delete(String id) async {
    await _store.record(id).delete(_db);
  }

  Future<void> clearAll() async {
    await _store.delete(_db);
  }

  Future<Set<String>> findAllIds() async {
    final snapshots = await _store.find(_db);
    return snapshots.map((s) => s.key).toSet();
  }
}