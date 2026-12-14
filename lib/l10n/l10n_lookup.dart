import 'package:flutter/widgets.dart';

import '../domain/capture/capture_frames.dart';
import '../domain/record/record_models.dart';
import '../domain/store/record_store_state.dart';
import 'app_localizations.dart';

CaptureFrame? captureFrameFor(
  SnapshotRecord record,
  List<CustomRatio> customRatios,
) {
  final id = record.frameId;
  if (id == null) return null;
  final builtin = builtinById(id);
  if (builtin != null) return builtin;
  for (final ratio in customRatios) {
    if (ratio.id == id) return ratio.toFrame();
  }
  return null;
}

String _hhmm(DateTime time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension L10nLabels on AppLocalizations {
  String fieldLabel(FieldKey key) {
    return switch (key) {
      FieldKey.name => fieldName,
      FieldKey.gender => fieldGender,
      FieldKey.ethnicity => fieldEthnicity,
      FieldKey.birthDate => fieldBirthDate,
      FieldKey.idNumber => fieldIdNumber,
      FieldKey.address => fieldAddress,
      FieldKey.issuer => fieldIssuer,
      FieldKey.validPeriod => fieldValidPeriod,
      FieldKey.householdRelation => fieldHouseholdRelation,
      FieldKey.passportNumber => fieldPassportNumber,
      FieldKey.vehicleClass => fieldVehicleClass,
      FieldKey.cardNumber => fieldCardNumber,
      FieldKey.expiry => fieldExpiry,
      FieldKey.vin => fieldVin,
      FieldKey.plateNumber => fieldPlateNumber,
      FieldKey.plateColor => fieldPlateColor,
      FieldKey.recognizedText => fieldRecognizedText,
      FieldKey.note => fieldNote,
    };
  }

  String recordFrameTitle(
    SnapshotRecord record, {
    List<CustomRatio> customRatios = const [],
  }) {
    return recordTypeLabel(record, customRatios: customRatios);
  }

  /// `分组·规格`, one label per [FrameTemplate].
  String recordTypeLabel(
    SnapshotRecord record, {
    List<CustomRatio> customRatios = const [],
  }) {
    final frame = captureFrameFor(record, customRatios);
    final group = frame?.group ?? record.group ?? FrameGroup.custom;
    final spec = frame == null ? '' : frameLabel(frame);
    final name = groupLabel(group);
    if (spec.isEmpty) return name;
    return '$name·$spec';
  }

  String clockLabel(SnapshotRecord record) {
    final saved = record.savedAt?.toLocal();
    if (saved != null) return _hhmm(saved);
    return switch (record.time) {
      RecordTime.justNow => _hhmm(DateTime.now()),
      RecordTime.todayMorning => '09:41',
      RecordTime.yesterdayEvening => '18:22',
      RecordTime.july18 => '16:05',
    };
  }

  String categoryLabel(FrameGroup? group) {
    return switch (group) {
      FrameGroup.certificate => categoryId,
      FrameGroup.plate => categoryPlate,
      _ => categoryText,
    };
  }

  String timeLabel(RecordTime time) {
    return switch (time) {
      RecordTime.justNow => timeJustNow,
      RecordTime.todayMorning => timeTodayMorning,
      RecordTime.yesterdayEvening => timeYesterdayEvening,
      RecordTime.july18 => timeJuly18,
    };
  }

  String groupLabel(FrameGroup group) {
    return switch (group) {
      FrameGroup.file => groupFile,
      FrameGroup.certificate => groupCertificate,
      FrameGroup.portrait => groupPortrait,
      FrameGroup.plate => groupPlate,
      FrameGroup.receipt => groupReceipt,
      FrameGroup.custom => groupCustom,
    };
  }

  String frameLabel(CaptureFrame frame) {
    final custom = frame.customName;
    if (custom != null && custom.isNotEmpty) return custom;
    return switch (frame.id) {
      'a4' => frameA4,
      'a3' => frameA3,
      'a5' => frameA5,
      'b5' => frameB5,
      'letter' => frameLetter,
      'card' => frameCard,
      'id-card' => frameIdCard,
      'household' => frameHousehold,
      'passport' => framePassport,
      'license' => frameLicense,
      'us-license' || 'eu-license' || 'intl-license' => frameDriverLicense,
      'national-id' => frameNationalId,
      'bank' => frameBank,
      'social' => frameSocial,
      'vehicle' => frameVehicle,
      'photo' => framePhoto,
      'photo-small' => framePhotoSmall,
      'photo-large' => framePhotoLarge,
      'photo-2' => framePhoto2,
      'visa' => frameVisa,
      'blue' => frameBlue,
      'green' => frameGreen,
      'yellow' => frameYellow,
      'moto' => frameMoto,
      'us-plate' ||
      'de-plate' ||
      'fr-plate' ||
      'gb-plate' ||
      'it-plate' ||
      'es-plate' ||
      'nl-plate' ||
      'sg-plate' ||
      'my-plate' ||
      'th-plate' ||
      'id-plate' ||
      'vn-plate' ||
      'ph-plate' ||
      'intl-plate' => frameLocalPlate,
      'invoice' => frameInvoice,
      'slip' => frameSlip,
      'qr' => frameQr,
      'r11' => frame11,
      'r34' => frame34,
      'r43' => frame43,
      'r23' => frame23,
      'r32' => frame32,
      'r916' => frame916,
      'r169' => frame169,
      _ => frame.id,
    };
  }

  String languageLabel(String? code) {
    return switch (code) {
      'zh' => languageChinese,
      'en' => languageEnglish,
      _ => languageSystem,
    };
  }

  String appearanceLabel(String? code) {
    return switch (code) {
      'light' => appearanceLight,
      'dark' => appearanceDark,
      _ => appearanceSystem,
    };
  }
}

String fieldText(
  RecordField field,
  AppLocalizations l10n, {
  required bool mask,
}) {
  if (mask && field.masked != null) return field.masked!;
  return switch (field.value) {
    FieldValue.bluePlate => l10n.sampleBluePlate,
    FieldValue.greenPlate => l10n.sampleGreenPlate,
    FieldValue.yellowPlate => l10n.sampleYellowPlate,
    FieldValue.motoPlate => l10n.sampleMotoPlate,
    FieldValue.checkOriginal => l10n.sampleCheckOriginal,
    FieldValue.ocrUnavailable => l10n.ocrUnavailable,
    FieldValue.unrecognized => l10n.fieldUnrecognized,
    null => field.plain,
  };
}

String joinedRecordText(
  SnapshotRecord record,
  AppLocalizations l10n, {
  required bool mask,
}) {
  return record.activeFields
      .map((field) => fieldText(field, l10n, mask: mask).trim())
      .where((value) => value.isNotEmpty)
      .join('\n');
}

List<SnapshotRecord> visibleRecords(
  RecordStoreState state,
  AppLocalizations l10n,
) {
  final keyword = state.query.trim().toLowerCase();
  if (keyword.isEmpty) return List.unmodifiable(state.records);
  return state.records
      .where((record) {
        final blob = [
          l10n.recordTypeLabel(
            record,
            customRatios: state.customRatios,
          ),
          l10n.clockLabel(record),
          record.tileSummary(false),
          record.tileSummary(true),
          record.summary(false),
          record.summary(true),
          ...record.activeFields.expand(
            (field) => [
              l10n.fieldLabel(field.key),
              field.plain,
              field.masked ?? '',
              fieldText(field, l10n, mask: false),
            ],
          ),
        ].join(' ').toLowerCase();
        return blob.contains(keyword);
      })
      .toList(growable: false);
}
