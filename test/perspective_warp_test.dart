import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:snapshots/recognition/perspective_warp.dart';

void main() {
  test('四角内容截取后拉成矩形', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final image = img.Image(width: 80, height: 60);
    img.fill(image, color: img.ColorRgb8(20, 40, 60));
    final bytes = img.encodeJpg(image);
    const corners = [
      Offset(0.1, 0.1),
      Offset(0.9, 0.15),
      Offset(0.85, 0.9),
      Offset(0.15, 0.8),
    ];
    final region = PerspectiveWarp.cropBounds(
      sourceBytes: bytes,
      cornersNormalized: corners,
    );
    expect(region, isNotNull);
    expect(region, isNotEmpty);

    final warped = await PerspectiveWarp.warp(
      sourceBytes: bytes,
      cornersNormalized: corners,
    );
    expect(warped, isNotNull);
    expect(warped!.width, greaterThan(10));
    expect(warped.height, greaterThan(10));
    expect(warped.bytes, isNotEmpty);
  });
}
