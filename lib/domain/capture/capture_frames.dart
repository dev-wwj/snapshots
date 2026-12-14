import 'capture_country.dart';

enum FrameGroup {
  file,
  certificate,
  portrait,
  plate,
  receipt,
  custom;

  /// Groups that recognize text after the crop is confirmed.
  static const ocrWhitelist = <FrameGroup>{
    FrameGroup.file,
    FrameGroup.certificate,
    FrameGroup.plate,
    FrameGroup.receipt,
  };

  bool get supportsOcr => ocrWhitelist.contains(this);
}

/// Builtin capture frame. Field proofing switches on the template.
/// Whether OCR runs is [FrameGroup.supportsOcr].
enum FrameTemplate {
  a4('a4', FrameGroup.file),
  a3('a3', FrameGroup.file),
  a5('a5', FrameGroup.file),
  b5('b5', FrameGroup.file),
  letter('letter', FrameGroup.file),
  card('card', FrameGroup.file),
  idCard('id-card', FrameGroup.certificate),
  household('household', FrameGroup.certificate),
  passport('passport', FrameGroup.certificate),
  license('license', FrameGroup.certificate),
  bank('bank', FrameGroup.certificate),
  social('social', FrameGroup.certificate),
  vehicle('vehicle', FrameGroup.certificate),
  usLicense('us-license', FrameGroup.certificate),
  euLicense('eu-license', FrameGroup.certificate),
  nationalId('national-id', FrameGroup.certificate),
  intlLicense('intl-license', FrameGroup.certificate),
  photo('photo', FrameGroup.portrait),
  photoSmall('photo-small', FrameGroup.portrait),
  photoLarge('photo-large', FrameGroup.portrait),
  photo2('photo-2', FrameGroup.portrait),
  visa('visa', FrameGroup.portrait),
  blue('blue', FrameGroup.plate),
  green('green', FrameGroup.plate),
  yellow('yellow', FrameGroup.plate),
  moto('moto', FrameGroup.plate),
  usPlate('us-plate', FrameGroup.plate),
  dePlate('de-plate', FrameGroup.plate),
  frPlate('fr-plate', FrameGroup.plate),
  gbPlate('gb-plate', FrameGroup.plate),
  itPlate('it-plate', FrameGroup.plate),
  esPlate('es-plate', FrameGroup.plate),
  nlPlate('nl-plate', FrameGroup.plate),
  sgPlate('sg-plate', FrameGroup.plate),
  myPlate('my-plate', FrameGroup.plate),
  thPlate('th-plate', FrameGroup.plate),
  idPlate('id-plate', FrameGroup.plate),
  vnPlate('vn-plate', FrameGroup.plate),
  phPlate('ph-plate', FrameGroup.plate),
  intlPlate('intl-plate', FrameGroup.plate),
  invoice('invoice', FrameGroup.receipt),
  slip('slip', FrameGroup.receipt),
  qr('qr', FrameGroup.receipt),
  r11('r11', FrameGroup.custom),
  r34('r34', FrameGroup.custom),
  r43('r43', FrameGroup.custom),
  r23('r23', FrameGroup.custom),
  r32('r32', FrameGroup.custom),
  r916('r916', FrameGroup.custom),
  r169('r169', FrameGroup.custom);

  const FrameTemplate(this.id, this.group);

  final String id;
  final FrameGroup group;

  static FrameTemplate? byId(String id) {
    for (final template in values) {
      if (template.id == id) return template;
    }
    return null;
  }
}

class CaptureFrame {
  const CaptureFrame({
    this.template,
    String? id,
    FrameGroup? group,
    required this.aspectWidth,
    required this.aspectHeight,
    this.windowScale = 1,
    this.customName,
  }) : _id = id,
       _group = group;

  final FrameTemplate? template;
  final String? _id;
  final FrameGroup? _group;
  final double aspectWidth;
  final double aspectHeight;
  final double windowScale;
  final String? customName;

  String get id => template?.id ?? _id!;
  FrameGroup get group => template?.group ?? _group!;

  double get aspect => aspectWidth / aspectHeight;
}

class CustomRatio {
  const CustomRatio({
    required this.id,
    required this.name,
    required this.width,
    required this.height,
  });

  final String id;
  final String name;
  final double width;
  final double height;

  CaptureFrame toFrame() {
    return CaptureFrame(
      id: id,
      group: FrameGroup.custom,
      aspectWidth: width,
      aspectHeight: height,
      customName: name,
    );
  }
}

const captureGroups = <FrameGroup>[
  FrameGroup.file,
  FrameGroup.certificate,
  FrameGroup.portrait,
  FrameGroup.plate,
  FrameGroup.receipt,
  FrameGroup.custom,
];

const builtinFrames = <CaptureFrame>[
  CaptureFrame(
    template: FrameTemplate.a4,
    aspectWidth: 210,
    aspectHeight: 297,
  ),
  CaptureFrame(
    template: FrameTemplate.a3,
    aspectWidth: 297,
    aspectHeight: 420,
    windowScale: 1.12,
  ),
  CaptureFrame(
    template: FrameTemplate.a5,
    aspectWidth: 148,
    aspectHeight: 210,
  ),
  CaptureFrame(
    template: FrameTemplate.b5,
    aspectWidth: 176,
    aspectHeight: 250,
  ),
  CaptureFrame(
    template: FrameTemplate.letter,
    aspectWidth: 216,
    aspectHeight: 279,
  ),
  CaptureFrame(
    template: FrameTemplate.card,
    aspectWidth: 90,
    aspectHeight: 54,
  ),
  CaptureFrame(
    template: FrameTemplate.idCard,
    aspectWidth: 85.6,
    aspectHeight: 54,
  ),
  CaptureFrame(
    template: FrameTemplate.household,
    aspectWidth: 143,
    aspectHeight: 105,
  ),
  CaptureFrame(
    template: FrameTemplate.passport,
    aspectWidth: 125,
    aspectHeight: 88,
  ),
  CaptureFrame(
    template: FrameTemplate.license,
    aspectWidth: 85.6,
    aspectHeight: 54,
  ),
  CaptureFrame(
    template: FrameTemplate.bank,
    aspectWidth: 85.6,
    aspectHeight: 54,
  ),
  CaptureFrame(
    template: FrameTemplate.social,
    aspectWidth: 85.6,
    aspectHeight: 54,
  ),
  CaptureFrame(
    template: FrameTemplate.vehicle,
    aspectWidth: 180,
    aspectHeight: 54,
  ),
  CaptureFrame(
    template: FrameTemplate.usLicense,
    aspectWidth: 85.6,
    aspectHeight: 54,
  ),
  CaptureFrame(
    template: FrameTemplate.euLicense,
    aspectWidth: 85.6,
    aspectHeight: 54,
  ),
  CaptureFrame(
    template: FrameTemplate.nationalId,
    aspectWidth: 85.6,
    aspectHeight: 54,
  ),
  CaptureFrame(
    template: FrameTemplate.intlLicense,
    aspectWidth: 85.6,
    aspectHeight: 54,
  ),
  CaptureFrame(
    template: FrameTemplate.photo,
    aspectWidth: 25,
    aspectHeight: 35,
  ),
  CaptureFrame(
    template: FrameTemplate.photoSmall,
    aspectWidth: 22,
    aspectHeight: 32,
    windowScale: 0.9,
  ),
  CaptureFrame(
    template: FrameTemplate.photoLarge,
    aspectWidth: 33,
    aspectHeight: 48,
    windowScale: 1.06,
  ),
  CaptureFrame(
    template: FrameTemplate.photo2,
    aspectWidth: 35,
    aspectHeight: 49,
    windowScale: 1.1,
  ),
  CaptureFrame(
    template: FrameTemplate.visa,
    aspectWidth: 35,
    aspectHeight: 45,
    windowScale: 1.04,
  ),
  CaptureFrame(
    template: FrameTemplate.blue,
    aspectWidth: 440,
    aspectHeight: 140,
  ),
  CaptureFrame(
    template: FrameTemplate.green,
    aspectWidth: 480,
    aspectHeight: 140,
  ),
  CaptureFrame(
    template: FrameTemplate.yellow,
    aspectWidth: 440,
    aspectHeight: 220,
  ),
  CaptureFrame(
    template: FrameTemplate.moto,
    aspectWidth: 220,
    aspectHeight: 140,
  ),
  CaptureFrame(template: FrameTemplate.usPlate, aspectWidth: 440, aspectHeight: 140),
  CaptureFrame(template: FrameTemplate.dePlate, aspectWidth: 440, aspectHeight: 140),
  CaptureFrame(template: FrameTemplate.frPlate, aspectWidth: 440, aspectHeight: 140),
  CaptureFrame(template: FrameTemplate.gbPlate, aspectWidth: 440, aspectHeight: 140),
  CaptureFrame(template: FrameTemplate.itPlate, aspectWidth: 440, aspectHeight: 140),
  CaptureFrame(template: FrameTemplate.esPlate, aspectWidth: 440, aspectHeight: 140),
  CaptureFrame(template: FrameTemplate.nlPlate, aspectWidth: 440, aspectHeight: 140),
  CaptureFrame(template: FrameTemplate.sgPlate, aspectWidth: 440, aspectHeight: 140),
  CaptureFrame(template: FrameTemplate.myPlate, aspectWidth: 440, aspectHeight: 140),
  CaptureFrame(template: FrameTemplate.thPlate, aspectWidth: 440, aspectHeight: 140),
  CaptureFrame(template: FrameTemplate.idPlate, aspectWidth: 440, aspectHeight: 140),
  CaptureFrame(template: FrameTemplate.vnPlate, aspectWidth: 440, aspectHeight: 140),
  CaptureFrame(template: FrameTemplate.phPlate, aspectWidth: 440, aspectHeight: 140),
  CaptureFrame(template: FrameTemplate.intlPlate, aspectWidth: 440, aspectHeight: 140),
  CaptureFrame(
    template: FrameTemplate.invoice,
    aspectWidth: 240,
    aspectHeight: 140,
  ),
  CaptureFrame(
    template: FrameTemplate.slip,
    aspectWidth: 80,
    aspectHeight: 180,
  ),
  CaptureFrame(
    template: FrameTemplate.qr,
    aspectWidth: 1,
    aspectHeight: 1,
  ),
  CaptureFrame(
    template: FrameTemplate.r11,
    aspectWidth: 1,
    aspectHeight: 1,
  ),
  CaptureFrame(
    template: FrameTemplate.r34,
    aspectWidth: 3,
    aspectHeight: 4,
  ),
  CaptureFrame(
    template: FrameTemplate.r43,
    aspectWidth: 4,
    aspectHeight: 3,
  ),
  CaptureFrame(
    template: FrameTemplate.r23,
    aspectWidth: 2,
    aspectHeight: 3,
  ),
  CaptureFrame(
    template: FrameTemplate.r32,
    aspectWidth: 3,
    aspectHeight: 2,
  ),
  CaptureFrame(
    template: FrameTemplate.r916,
    aspectWidth: 9,
    aspectHeight: 16,
  ),
  CaptureFrame(
    template: FrameTemplate.r169,
    aspectWidth: 16,
    aspectHeight: 9,
  ),
];

const defaultFrameId = <FrameGroup, String>{
  FrameGroup.file: 'a4',
  FrameGroup.certificate: 'id-card',
  FrameGroup.portrait: 'photo',
  FrameGroup.plate: 'blue',
  FrameGroup.receipt: 'invoice',
  FrameGroup.custom: 'r34',
};

List<CaptureFrame> framesIn(
  FrameGroup group,
  List<CustomRatio> custom, {
  String? country,
}) {
  if (group == FrameGroup.certificate || group == FrameGroup.plate) {
    final ids = group == FrameGroup.certificate
        ? certificateFrameIds(country)
        : plateFrameIds(country);
    return [for (final id in ids) builtinById(id)!];
  }
  final builtin = builtinFrames.where((frame) => frame.group == group);
  if (group != FrameGroup.custom) return builtin.toList(growable: false);
  return [...builtin, for (final ratio in custom) ratio.toFrame()];
}

CaptureFrame? builtinById(String id) {
  for (final frame in builtinFrames) {
    if (frame.id == id) return frame;
  }
  return null;
}
