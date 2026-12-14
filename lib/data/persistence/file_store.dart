import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import 'storage_paths.dart';

class FileStore {
  FileStore(this.rootDir);

  final String rootDir;

  String absolutePath(String relativePath) => p.join(rootDir, relativePath);

  File file(String relativePath) => File(absolutePath(relativePath));

  Future<void> writeRecordMedia({
    required String recordId,
    required Uint8List originalBytes,
    required Uint8List cropBytes,
  }) async {
    final dir = Directory(absolutePath(recordRelativeDir(recordId)));
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    await file(originalRelPath(recordId)).writeAsBytes(originalBytes, flush: true);
    await file(cropRelPath(recordId)).writeAsBytes(cropBytes, flush: true);
  }

  bool mediaExists(String? relativePath) {
    if (relativePath == null || relativePath.isEmpty) return false;
    return file(relativePath).existsSync();
  }

  Future<void> deleteRecordDir(String recordId) async {
    final dir = Directory(absolutePath(recordRelativeDir(recordId)));
    if (dir.existsSync()) {
      await dir.delete(recursive: true);
    }
  }

  Future<void> deleteAllRecordDirs() async {
    final dir = Directory(p.join(rootDir, recordsDirName));
    if (dir.existsSync()) {
      await dir.delete(recursive: true);
    }
  }

  Future<void> reconcileOrphanDirs(Set<String> knownIds) async {
    final base = Directory(p.join(rootDir, recordsDirName));
    if (!base.existsSync()) return;
    for (final entity in base.listSync()) {
      if (entity is! Directory) continue;
      final id = p.basename(entity.path);
      if (!knownIds.contains(id)) {
        await entity.delete(recursive: true);
      }
    }
  }
}