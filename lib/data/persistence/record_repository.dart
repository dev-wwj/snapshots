import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast.dart';
import 'package:sembast/sembast_io.dart';

import '../../domain/record/record_models.dart';
import '../store/record_store.dart';
import 'file_store.dart';
import 'record_database.dart';
import 'storage_paths.dart';
import 'user_prefs_store.dart';

class RecordRepository {
  RecordRepository._({
    required this.rootDir,
    required this.files,
    required this.records,
    required this.prefs,
    required Database db,
  }) : _db = db;

  final String rootDir;
  final FileStore files;
  final RecordDatabase records;
  final UserPrefsStore prefs;
  final Database _db;

  static RecordRepository? _testingInstance;

  static Future<RecordRepository> open() async {
    if (_testingInstance != null) return _testingInstance!;
    final support = await getApplicationSupportDirectory();
    final root = p.join(support.path, snapshotsRootName);
    return openAtRoot(root, prefs: await UserPrefsStore.open());
  }

  static Future<RecordRepository> openAtRoot(
    String root, {
    UserPrefsStore? prefs,
  }) async {
    final dbPath = p.join(root, storeDbFileName);
    await Directory(root).create(recursive: true);
    final db = await databaseFactoryIo.openDatabase(dbPath);
    return RecordRepository._(
      rootDir: root,
      files: FileStore(root),
      records: RecordDatabase(db),
      prefs: prefs ?? await UserPrefsStore.open(),
      db: db,
    );
  }

  static void useForTesting(RecordRepository? repo) {
    _testingInstance = repo;
  }

  Future<void> close() async {
    await _db.close();
  }

  Future<UserPrefsSnapshot> loadPrefs() => Future.value(prefs.load());

  Future<List<SnapshotRecord>> loadAndReconcileRecords() async {
    var list = await records.loadAll();
    final kept = <SnapshotRecord>[];
    for (final record in list) {
      final ok = files.mediaExists(record.originalRelPath) &&
          files.mediaExists(record.cropRelPath);
      if (ok) {
        kept.add(record);
      } else {
        await records.delete(record.id);
        await files.deleteRecordDir(record.id);
      }
    }
    final ids = kept.map((r) => r.id).toSet();
    await files.reconcileOrphanDirs(ids);
    return kept;
  }

  /// Writes media first, then DB. Rolls back files on DB failure.
  Future<void> persistSavedRecord({
    required SnapshotRecord record,
    required Uint8List originalBytes,
    required Uint8List cropBytes,
  }) async {
    await files.writeRecordMedia(
      recordId: record.id,
      originalBytes: originalBytes,
      cropBytes: cropBytes,
    );
    try {
      await records.put(record);
    } catch (error) {
      await files.deleteRecordDir(record.id);
      rethrow;
    }
  }

  Future<void> persistRecordMetadata(SnapshotRecord record) async {
    await records.put(record);
  }

  Future<void> deleteRecord(String id) async {
    await records.delete(id);
    await files.deleteRecordDir(id);
  }

  Future<void> clearAllCaptureData() async {
    await records.clearAll();
    await files.deleteAllRecordDirs();
  }

  Future<void> savePrefs(RecordStore store) => prefs.saveFromStore(store);
}