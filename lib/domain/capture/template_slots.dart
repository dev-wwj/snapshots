import 'dart:ui';

import '../record/field_key.dart';
import '../record/record_field.dart';
import 'capture_frames.dart';

enum TemplateSlotLayoutSource { template, ocrGeometry }

class TemplateSlot {
  const TemplateSlot({
    required this.key,
    required this.region,
    this.labelKey,
  });

  final FieldKey key;
  final Rect region;
  final FieldKey? labelKey;
}

/// Detail row order. The ID card frame shows the back slots when the proof
/// result is the reverse side.
List<FieldKey> detailFieldOrder(String frameId, List<RecordField> fields) {
  if (FrameTemplate.byId(frameId) == FrameTemplate.idCard) {
    final keys = fields.map((field) => field.key).toSet();
    final back = keys.contains(FieldKey.issuer) || keys.contains(FieldKey.validPeriod);
    final front = keys.contains(FieldKey.name) ||
        keys.contains(FieldKey.idNumber) ||
        keys.contains(FieldKey.birthDate) ||
        keys.contains(FieldKey.gender);
    if (back && !front) {
      return const [FieldKey.issuer, FieldKey.validPeriod];
    }
  }
  return templateSlotsForFrame(frameId).map((slot) => slot.key).toList();
}

List<TemplateSlot> templateSlotsForFrame(String frameId) {
  return switch (FrameTemplate.byId(frameId)) {
    FrameTemplate.idCard => const [
      TemplateSlot(key: FieldKey.name, region: Rect.fromLTWH(0.28, 0.10, 0.62, 0.10)),
      TemplateSlot(key: FieldKey.gender, region: Rect.fromLTWH(0.28, 0.22, 0.22, 0.08)),
      TemplateSlot(key: FieldKey.ethnicity, region: Rect.fromLTWH(0.62, 0.22, 0.28, 0.08)),
      TemplateSlot(key: FieldKey.birthDate, region: Rect.fromLTWH(0.28, 0.32, 0.62, 0.10)),
      TemplateSlot(key: FieldKey.address, region: Rect.fromLTWH(0.28, 0.44, 0.62, 0.22)),
      TemplateSlot(key: FieldKey.idNumber, region: Rect.fromLTWH(0.28, 0.78, 0.66, 0.12)),
    ],
    FrameTemplate.household => const [
      TemplateSlot(key: FieldKey.name, region: Rect.fromLTWH(0.2, 0.12, 0.7, 0.1)),
      TemplateSlot(key: FieldKey.householdRelation, region: Rect.fromLTWH(0.2, 0.24, 0.7, 0.1)),
      TemplateSlot(key: FieldKey.gender, region: Rect.fromLTWH(0.2, 0.36, 0.3, 0.08)),
      TemplateSlot(key: FieldKey.birthDate, region: Rect.fromLTWH(0.2, 0.46, 0.7, 0.1)),
      TemplateSlot(key: FieldKey.address, region: Rect.fromLTWH(0.2, 0.58, 0.7, 0.16)),
      TemplateSlot(key: FieldKey.idNumber, region: Rect.fromLTWH(0.2, 0.78, 0.7, 0.1)),
    ],
    FrameTemplate.passport => const [
      TemplateSlot(key: FieldKey.name, region: Rect.fromLTWH(0.3, 0.2, 0.6, 0.12)),
      TemplateSlot(key: FieldKey.passportNumber, region: Rect.fromLTWH(0.3, 0.4, 0.6, 0.12)),
    ],
    FrameTemplate.license => const [
      TemplateSlot(key: FieldKey.name, region: Rect.fromLTWH(0.28, 0.16, 0.6, 0.1)),
      TemplateSlot(key: FieldKey.idNumber, region: Rect.fromLTWH(0.28, 0.3, 0.6, 0.1)),
      TemplateSlot(key: FieldKey.vehicleClass, region: Rect.fromLTWH(0.28, 0.44, 0.4, 0.1)),
      TemplateSlot(key: FieldKey.validPeriod, region: Rect.fromLTWH(0.28, 0.58, 0.6, 0.12)),
    ],
    FrameTemplate.bank => const [
      TemplateSlot(key: FieldKey.cardNumber, region: Rect.fromLTWH(0.08, 0.4, 0.84, 0.16)),
      TemplateSlot(key: FieldKey.expiry, region: Rect.fromLTWH(0.08, 0.62, 0.4, 0.12)),
    ],
    FrameTemplate.social => const [
      TemplateSlot(key: FieldKey.name, region: Rect.fromLTWH(0.28, 0.16, 0.6, 0.1)),
      TemplateSlot(key: FieldKey.idNumber, region: Rect.fromLTWH(0.28, 0.36, 0.6, 0.12)),
      TemplateSlot(key: FieldKey.cardNumber, region: Rect.fromLTWH(0.28, 0.56, 0.6, 0.12)),
    ],
    FrameTemplate.vehicle => const [
      TemplateSlot(key: FieldKey.plateNumber, region: Rect.fromLTWH(0.2, 0.2, 0.6, 0.16)),
      TemplateSlot(key: FieldKey.vin, region: Rect.fromLTWH(0.2, 0.46, 0.7, 0.16)),
    ],
    FrameTemplate.blue ||
    FrameTemplate.green ||
    FrameTemplate.yellow ||
    FrameTemplate.moto => const [
      TemplateSlot(
        key: FieldKey.plateNumber,
        region: Rect.fromLTWH(0.1, 0.38, 0.8, 0.24),
      ),
    ],
    _ => FrameTemplate.byId(frameId)?.group.supportsOcr == false
        ? const []
        : const [
            TemplateSlot(
              key: FieldKey.recognizedText,
              region: Rect.fromLTWH(0.08, 0.12, 0.84, 0.76),
            ),
          ],
  };
}