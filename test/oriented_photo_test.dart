import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:snapshots/recognition/oriented_photo.dart';

void main() {
  test('upright jpeg keeps original bytes', () {
    final image = img.Image(width: 40, height: 20);
    final bytes = Uint8List.fromList(img.encodeJpg(image));
    final prepared = preparePhotoBytes(bytes);
    expect(prepared.width, 40);
    expect(prepared.height, 20);
    expect(prepared.bytes, bytes);
  });

  test('orientedPhoto returns pending dimensions', () async {
    final image = img.Image(width: 12, height: 8);
    final bytes = Uint8List.fromList(img.encodeJpg(image));
    final pending = await orientedPhoto(bytes);
    expect(pending.width, 12);
    expect(pending.height, 8);
    expect(pending.bytes, isNotEmpty);
  });

  test('invalid bytes pass through', () {
    final bytes = Uint8List.fromList([0, 1, 2]);
    final prepared = preparePhotoBytes(bytes);
    expect(prepared.bytes, bytes);
    expect(prepared.width, 0);
  });
}