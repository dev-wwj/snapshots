import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import '../domain/record/record_models.dart';

/// Serializable result for [compute]. Maps to [PendingPhoto] on the UI isolate.
class PreparedPhoto {
  const PreparedPhoto({
    required this.bytes,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;
  final int width;
  final int height;
}

/// Bakes EXIF orientation off the UI thread. Skips re-encoding when upright.
@pragma('vm:entry-point')
PreparedPhoto preparePhotoBytes(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    return PreparedPhoto(bytes: bytes, width: 0, height: 0);
  }

  final upright = !decoded.exif.imageIfd.hasOrientation ||
      decoded.exif.imageIfd.orientation == 1;
  if (upright) {
    return PreparedPhoto(
      bytes: bytes,
      width: decoded.width,
      height: decoded.height,
    );
  }

  final oriented = img.bakeOrientation(decoded);
  final jpg = Uint8List.fromList(img.encodeJpg(oriented, quality: 92));
  return PreparedPhoto(
    bytes: jpg,
    width: oriented.width,
    height: oriented.height,
  );
}

Future<PendingPhoto> orientedPhoto(Uint8List bytes) async {
  final prepared = await compute(preparePhotoBytes, bytes);
  return PendingPhoto(
    bytes: prepared.bytes,
    width: prepared.width,
    height: prepared.height,
  );
}