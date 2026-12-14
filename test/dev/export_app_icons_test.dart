import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _rasterizeSvgFile(String svgPath, String pngPath, int size) async {
  final svgString = await File(svgPath).readAsString();
  const viewBox = 1024.0;
  final pictureInfo = await vg.loadPicture(SvgStringLoader(svgString), null);
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.scale(size / viewBox);
  canvas.drawPicture(pictureInfo.picture);
  final scaledPicture = recorder.endRecording();
  final image = await scaledPicture.toImage(size, size);
  pictureInfo.picture.dispose();
  scaledPicture.dispose();
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  await File(pngPath).parent.create(recursive: true);
  await File(pngPath).writeAsBytes(byteData!.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('export app icon PNGs from SVG masters', () async {
    final root = Directory.current.path;
    await _rasterizeSvgFile(
      '$root/design/app-icon/app_icon_light.svg',
      '$root/design/app-icon/exports/app_icon_1024.png',
      1024,
    );
    await _rasterizeSvgFile(
      '$root/design/app-icon/app_mark.svg',
      '$root/design/app-icon/exports/adaptive_foreground_1024.png',
      1024,
    );
  }, skip: Platform.environment['EXPORT_APP_ICONS'] != '1');
}
