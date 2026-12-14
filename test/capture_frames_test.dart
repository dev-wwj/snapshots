import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:snapshots/domain/capture/capture_frames.dart';
import 'package:snapshots/domain/capture/crop_region.dart';

/// Product/Penpot mm pairs (width × height). Keep in sync with `builtinFrames`.
const expectedMmById = <String, (double, double)>{
  'a4': (210, 297),
  'a3': (297, 420),
  'a5': (148, 210),
  'b5': (176, 250),
  'letter': (216, 279),
  'card': (90, 54),
  'id-card': (85.6, 54),
  'household': (143, 105),
  'passport': (125, 88),
  'license': (85.6, 54),
  'bank': (85.6, 54),
  'social': (85.6, 54),
  'vehicle': (180, 54),
  'us-license': (85.6, 54),
  'eu-license': (85.6, 54),
  'national-id': (85.6, 54),
  'intl-license': (85.6, 54),
  'photo': (25, 35),
  'photo-small': (22, 32),
  'photo-large': (33, 48),
  'photo-2': (35, 49),
  'visa': (35, 45),
  'blue': (440, 140),
  'green': (480, 140),
  'yellow': (440, 220),
  'moto': (220, 140),
  'us-plate': (440, 140),
  'de-plate': (440, 140),
  'fr-plate': (440, 140),
  'gb-plate': (440, 140),
  'it-plate': (440, 140),
  'es-plate': (440, 140),
  'nl-plate': (440, 140),
  'sg-plate': (440, 140),
  'my-plate': (440, 140),
  'th-plate': (440, 140),
  'id-plate': (440, 140),
  'vn-plate': (440, 140),
  'ph-plate': (440, 140),
  'intl-plate': (440, 140),
  'invoice': (240, 140),
  'slip': (80, 180),
  'qr': (1, 1),
  'r11': (1, 1),
  'r34': (3, 4),
  'r43': (4, 3),
  'r23': (2, 3),
  'r32': (3, 2),
  'r916': (9, 16),
  'r169': (16, 9),
};

void main() {
  test('内置框毫米尺寸与规格表一致', () {
    for (final frame in builtinFrames) {
      final expected = expectedMmById[frame.id];
      expect(expected, isNotNull, reason: 'missing spec for ${frame.id}');
      expect(frame.aspectWidth, expected!.$1);
      expect(frame.aspectHeight, expected.$2);
      expect(
        frame.aspect,
        closeTo(expected.$1 / expected.$2, 0.0001),
      );
    }
    expect(expectedMmById.length, builtinFrames.length);
  });

  test('取景台 342×492 上默认框视觉比例等于毫米 aspect', () {
    const viewW = 342.0;
    const viewH = 492.0;
    final viewAspect = viewW / viewH;
    for (final frame in builtinFrames) {
      final crop = CropRegion.defaultForAspect(
        frame.aspect,
        viewAspect: viewAspect,
      );
      final px = crop.toPixel(const Size(viewW, viewH));
      final pw = (px[1] - px[0]).distance;
      final ph = (px[3] - px[0]).distance;
      expect(pw / ph, closeTo(frame.aspect, 0.02));
    }
  });

  test('归一化宽高比按 viewAspect 校正', () {
    const docAspect = 210 / 297;
    const viewAspect = 342 / 492;
    final crop = CropRegion.defaultForAspect(
      docAspect,
      viewAspect: viewAspect,
    );
    final w = crop.corners[1].dx - crop.corners[0].dx;
    final h = crop.corners[3].dy - crop.corners[0].dy;
    expect(w / h, closeTo(docAspect / viewAspect, 0.001));
  });

  test('OCR 白名单只包含文件、卡证、车牌和票据', () {
    expect(
      FrameGroup.ocrWhitelist,
      {FrameGroup.file, FrameGroup.certificate, FrameGroup.plate, FrameGroup.receipt},
    );
    for (final group in FrameGroup.values) {
      expect(
        group.supportsOcr,
        FrameGroup.ocrWhitelist.contains(group),
        reason: group.name,
      );
    }
    expect(FrameGroup.portrait.supportsOcr, isFalse);
    expect(FrameGroup.custom.supportsOcr, isFalse);
  });

  test('极扁车牌使用较小 default fill', () {
    final plate = builtinById('blue')!;
    final doc = builtinById('a4')!;
    final plateFill = _normalizedArea(
      CropRegion.defaultForAspect(plate.aspect),
    );
    final docFill = _normalizedArea(CropRegion.defaultForAspect(doc.aspect));
    expect(plateFill, lessThan(docFill));
  });
}

double _normalizedArea(CropRegion crop) {
  final w = crop.corners[1].dx - crop.corners[0].dx;
  final h = crop.corners[3].dy - crop.corners[0].dy;
  return w * h;
}