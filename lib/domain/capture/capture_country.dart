import 'dart:ui';

import 'capture_frames.dart';
import 'iso_countries.dart';

/// `null` preference follows [systemLocale]. A resolved `null` means the
/// generic passport / ID / licence catalogue and the loose plate rule.
String? resolveCaptureCountry({
  required String? preference,
  required Locale systemLocale,
  required String? appLanguageCode,
}) {
  final picked = preference?.toUpperCase();
  if (picked != null && isIsoCountry(picked)) return picked;
  final system = systemLocale.countryCode?.toUpperCase();
  if (system != null && isIsoCountry(system)) return system;
  final uiChinese = appLanguageCode == 'zh' ||
      (appLanguageCode == null && systemLocale.languageCode == 'zh');
  if (uiChinese) return 'CN';
  return null;
}

const cnCertificateFrames = <String>[
  'id-card',
  'household',
  'passport',
  'license',
  'bank',
  'social',
  'vehicle',
];

const cnPlateFrames = <String>['blue', 'green', 'yellow', 'moto'];

const euLicenseCountries = <String>{'DE', 'FR', 'GB', 'IT', 'ES', 'NL'};

const seaIdCountries = <String>{'SG', 'MY', 'TH', 'ID', 'VN', 'PH'};

List<String> certificateFrameIds(String? country) {
  if (country == 'CN') return cnCertificateFrames;
  if (country == 'US') return const ['us-license', 'passport'];
  if (euLicenseCountries.contains(country)) {
    return const ['passport', 'eu-license'];
  }
  if (seaIdCountries.contains(country)) {
    return const ['passport', 'national-id'];
  }
  return const ['passport', 'national-id', 'intl-license'];
}

List<String> plateFrameIds(String? country) {
  if (country == 'CN') return cnPlateFrames;
  return [plateFrameIdFor(country)];
}

String plateFrameIdFor(String? country) {
  return switch (country) {
    'US' => 'us-plate',
    'DE' => 'de-plate',
    'FR' => 'fr-plate',
    'GB' => 'gb-plate',
    'IT' => 'it-plate',
    'ES' => 'es-plate',
    'NL' => 'nl-plate',
    'SG' => 'sg-plate',
    'MY' => 'my-plate',
    'TH' => 'th-plate',
    'ID' => 'id-plate',
    'VN' => 'vn-plate',
    'PH' => 'ph-plate',
    _ => 'intl-plate',
  };
}

String defaultFrameFor(FrameGroup group, String? country) {
  return switch (group) {
    FrameGroup.certificate => certificateFrameIds(country).first,
    FrameGroup.plate => plateFrameIds(country).first,
    _ => defaultFrameId[group]!,
  };
}
