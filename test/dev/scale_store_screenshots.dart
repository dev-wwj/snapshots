import 'dart:io';

import 'package:image/image.dart' as img;

const _targets = <String, List<int>>{
  'iphone-6.3': [1206, 2622],
  'iphone-6.1': [1179, 2556],
  'iphone-duo': [1398, 2034],
  'iphone-duo-inner': [2853, 2007],
  'ipad-13': [2064, 2752],
  'play-phone': [1080, 2400],
};

void main() {
  for (final entry in _targets.entries) {
    final dir = Directory('docs/store-screenshots/${entry.key}');
    if (!dir.existsSync()) continue;
    for (final file in dir.listSync().whereType<File>()) {
      if (!file.path.endsWith('.png')) continue;
      final decoded = img.decodePng(file.readAsBytesSync());
      if (decoded == null) continue;
      final width = entry.value[0];
      final height = entry.value[1];
      if (decoded.width == width && decoded.height == height) continue;
      final scaled = img.copyResize(
        decoded,
        width: width,
        height: height,
        interpolation: img.Interpolation.nearest,
      );
      file.writeAsBytesSync(img.encodePng(scaled));
    }
  }
}
