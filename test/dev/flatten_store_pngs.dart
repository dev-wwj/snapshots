import 'dart:io';

import 'package:image/image.dart' as img;

void main() {
  final root = Directory('docs/store-screenshots');
  for (final entity in root.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.png')) continue;
    final decoded = img.decodePng(entity.readAsBytesSync());
    if (decoded == null) continue;
    if (!decoded.hasAlpha) continue;
    final flattened = img.Image(width: decoded.width, height: decoded.height);
    img.fill(flattened, color: img.ColorRgb8(0xF4, 0xF7, 0xF6));
    img.compositeImage(flattened, decoded, dstX: 0, dstY: 0);
    entity.writeAsBytesSync(img.encodePng(flattened));
  }
}