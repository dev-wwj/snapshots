import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snapshots/presentation/shared/media/ocr_line_label_layout.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const color = Color(0xFF162E2B);

  test('过小框不排版', () {
    const pts = [
      Offset(0, 0),
      Offset(6, 0),
      Offset(6, 6),
      Offset(0, 6),
    ];
    final layout = OcrLineLabelLayout.layout(
      text: '京A12345',
      viewPts: pts,
      color: color,
    );
    expect(layout, isNull);
  });

  test('宽扁框长车牌缩单行且无省略', () {
    const pts = [
      Offset(10, 20),
      Offset(210, 20),
      Offset(210, 44),
      Offset(10, 44),
    ];
    final layout = OcrLineLabelLayout.layout(
      text: '京A·D12345',
      viewPts: pts,
      color: color,
    );
    expect(layout, isNotNull);
    expect(layout!.maxLines, 1);
    expect(layout.ellipsis, isFalse);
    expect(layout.fontSize, lessThanOrEqualTo(24));
    expect(layout.fontSize, greaterThanOrEqualTo(8));
    expect(layout.angle, closeTo(0, 1e-9));
  });

  test('高框可双行', () {
    const pts = [
      Offset(0, 0),
      Offset(120, 0),
      Offset(120, 56),
      Offset(0, 56),
    ];
    final layout = OcrLineLabelLayout.layout(
      text: '中华人民共和国机动车驾驶证',
      viewPts: pts,
      color: color,
    );
    expect(layout, isNotNull);
    expect(layout!.maxLines, 2);
    expect(layout.ellipsis, isFalse);
  });

  test('斜顶边角度与顶边一致', () {
    const pts = [
      Offset(0, 0),
      Offset(100, 20),
      Offset(100, 44),
      Offset(0, 24),
    ];
    final layout = OcrLineLabelLayout.layout(
      text: '测试',
      viewPts: pts,
      color: color,
    );
    expect(layout, isNotNull);
    final expected = math.atan2(20, 100);
    expect(layout!.angle, closeTo(expected, 1e-9));
  });
}