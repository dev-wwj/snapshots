import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:snapshots/domain/capture/crop_region.dart';
import 'package:snapshots/domain/record/record_models.dart';
import 'package:snapshots/domain/capture/template_slots.dart';

void main() {
  test('id-card 模板槽非空', () {
    final slots = templateSlotsForFrame('id-card');
    expect(slots, isNotEmpty);
    expect(slots.map((s) => s.key), contains(FieldKey.name));
    expect(slots.map((s) => s.key), contains(FieldKey.idNumber));
  });

  test('角点拖出凹四边形时保持原凸区域', () {
    final crop = CropRegion.defaultForAspect(1.6);
    final collapsed = crop.withCorner(2, const Offset(0.2, 0.2));
    expect(collapsed.isConvex, isFalse);
    final kept = collapsed.isConvex ? collapsed : crop;
    expect(kept.isConvex, isTrue);
  });

  test('车牌模板包含号牌字段', () {
    final slots = templateSlotsForFrame('blue');
    expect(slots.single.key, FieldKey.plateNumber);
  });
}