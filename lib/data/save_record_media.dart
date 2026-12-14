import 'dart:io';

import 'package:gal/gal.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

enum ImageSaveKind { album, file }

class ImageSaveResult {
  const ImageSaveResult.album()
      : kind = ImageSaveKind.album,
        path = null;

  const ImageSaveResult.file(this.path) : kind = ImageSaveKind.file;

  final ImageSaveKind kind;
  final String? path;
}

Future<void> saveRecordImageToAlbum(String filePath) async {
  final file = File(filePath);
  if (!file.existsSync()) return;
  await Gal.putImage(filePath);
}

/// Phones and macOS use the photo library. Windows and Linux copy the file
/// into a local pictures folder and return that path.
Future<ImageSaveResult> saveRecordImage(String filePath) async {
  final file = File(filePath);
  if (!file.existsSync()) {
    throw StateError('missing image');
  }
  final album = Platform.isAndroid || Platform.isIOS || Platform.isMacOS;
  if (album) {
    try {
      await Gal.putImage(filePath);
      return const ImageSaveResult.album();
    } on Object {
      if (!Platform.isMacOS) rethrow;
    }
  }
  final saved = await _copyToPictures(file);
  return ImageSaveResult.file(saved);
}

Future<String> _copyToPictures(File file) async {
  Directory? base;
  try {
    base = await getDownloadsDirectory();
  } on Object {
    base = null;
  }
  base ??= await getApplicationDocumentsDirectory();
  final dir = Directory(p.join(base.path, 'Snapshots'));
  await dir.create(recursive: true);
  final dest = File(p.join(dir.path, p.basename(file.path)));
  await file.copy(dest.path);
  return dest.path;
}
