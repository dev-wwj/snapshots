import 'confusable_normalize.dart';

class LocalizedPlate {
  const LocalizedPlate(this.text, {required this.warning});

  final String text;
  final bool warning;
}

/// Country plate table. Countries without a row keep the original OCR text.
LocalizedPlate matchLocalizedPlate(String? country, List<String> lines) {
  final raw = _rawPlateLine(lines);
  if (raw == null) {
    return const LocalizedPlate('', warning: true);
  }
  final corrected = switch (country) {
    'US' => _matchUs(raw),
    'DE' => _matchGroups(
      raw,
      RegExp(r'^([A-Z]{1,3})[\s\-]+([A-Z]{1,2})[\s\-]+([0-9]{1,4})$'),
      (m) => '${m[1]} ${m[2]} ${m[3]}',
    ),
    'FR' => _matchGroups(
      raw,
      RegExp(r'^([A-Z]{2})[\s\-]*([0-9]{3})[\s\-]*([A-Z]{2})$'),
      (m) => '${m[1]}-${m[2]}-${m[3]}',
    ),
    'GB' => _matchGroups(
      raw,
      RegExp(r'^([A-Z]{2})[\s\-]*([0-9]{2})[\s\-]*([A-Z]{3})$'),
      (m) => '${m[1]}${m[2]} ${m[3]}',
    ),
    'IT' => _matchGroups(
      raw,
      RegExp(r'^([A-Z]{2})[\s\-]*([0-9]{3})[\s\-]*([A-Z]{2})$'),
      (m) => '${m[1]} ${m[2]} ${m[3]}',
    ),
    'ES' => _matchGroups(
      raw,
      RegExp(r'^([0-9]{4})[\s\-]*([A-Z]{3})$'),
      (m) => '${m[1]} ${m[2]}',
    ),
    'NL' => _matchGroups(
      raw,
      RegExp(r'^([A-Z]{2})[\s\-]*([0-9]{2})[\s\-]*([A-Z]{2})$'),
      (m) => '${m[1]}-${m[2]}-${m[3]}',
    ),
    'SG' => _matchGroups(
      raw,
      RegExp(r'^([A-Z]{1,3})[\s\-]*([0-9]{1,4})[\s\-]*([A-Z])$'),
      (m) => '${m[1]}${m[2]}${m[3]}',
    ),
    'MY' => _matchGroups(
      raw,
      RegExp(r'^([A-Z]{1,3})[\s\-]*([0-9]{1,4})$'),
      (m) => '${m[1]} ${m[2]}',
    ),
    'TH' => _matchGroups(
      raw,
      RegExp(r'^([\u0E01-\u0E2E]{1,2}|[A-Z]{1,2})[\s\-]*([0-9]{1,4})$'),
      (m) => '${m[1]} ${m[2]}',
    ),
    'ID' => _matchGroups(
      raw,
      RegExp(r'^([A-Z]{1,2})[\s\-]*([0-9]{1,4})[\s\-]*([A-Z]{0,3})$'),
      (m) => [m[1], m[2], if (m[3]!.isNotEmpty) m[3]].join(' '),
    ),
    'VN' => _matchGroups(
      raw,
      RegExp(r'^([0-9]{2}[A-Z][0-9]?)[\s\-]*([0-9]{4,5})$'),
      (m) => '${m[1]}-${m[2]}',
    ),
    'PH' => _matchGroups(
      raw,
      RegExp(r'^([A-Z]{3})[\s\-]*([0-9]{3,4})$'),
      (m) => '${m[1]} ${m[2]}',
    ),
    _ => null,
  };
  if (corrected != null) return LocalizedPlate(corrected, warning: false);
  return LocalizedPlate(raw, warning: true);
}

String? _matchUs(String raw) {
  const patterns = ['LLLDDD', 'LLLDDDD', 'DLLLDDD', 'LLLDDDL', 'DDDLLL'];
  final compact = raw.toUpperCase().replaceAll(ConfusableNormalize.plateSeparators, '');
  for (final match in RegExp(r'[A-Z0-9]+').allMatches(compact)) {
    final token = match.group(0)!;
    for (final pattern in patterns) {
      final fitted = _fitSlots(token, pattern);
      if (fitted != null) return fitted;
    }
  }
  return null;
}

String? _fitSlots(String token, String slots) {
  if (token.length != slots.length) return null;
  final out = StringBuffer();
  for (var i = 0; i < slots.length; i++) {
    final mapped = slots[i] == 'L' ? _asLetter(token[i]) : _asDigit(token[i]);
    if (mapped == null) return null;
    out.write(mapped);
  }
  return out.toString();
}

String? _asLetter(String ch) {
  return switch (ch) {
    '0' => 'O',
    '1' => 'I',
    '5' => 'S',
    _ => RegExp(r'[A-Z]').hasMatch(ch) ? ch : null,
  };
}

String? _asDigit(String ch) {
  return switch (ch) {
    'O' => '0',
    'I' || 'L' => '1',
    'S' => '5',
    _ => RegExp(r'[0-9]').hasMatch(ch) ? ch : null,
  };
}

String? _matchGroups(
  String raw,
  RegExp pattern,
  String Function(List<String?> groups) format,
) {
  final upper = raw.toUpperCase().trim();
  for (final candidate in [upper, upper.replaceAll('O', '0').replaceAll('I', '1')]) {
    final match = pattern.firstMatch(candidate.replaceAll(RegExp(r'\s+'), ' '));
    if (match == null) continue;
    return format([
      for (var i = 0; i <= match.groupCount; i++) match.group(i),
    ]);
  }
  return null;
}

String? _rawPlateLine(List<String> lines) {
  String? best;
  var bestScore = 0;
  for (final line in lines) {
    final trimmed = line.trim();
    if (trimmed.isEmpty) continue;
    final score = trimmed.replaceAll(RegExp(r'[^0-9A-Za-z\u4e00-\u9fff]'), '').length;
    if (score <= bestScore) continue;
    bestScore = score;
    best = trimmed;
  }
  if (best == null) return null;
  return best.replaceAll(':', '·').replaceAll('：', '·');
}
