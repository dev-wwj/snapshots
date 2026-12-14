import 'gb11643.dart';

/// Check digits and date checks used by fixed-template proofing.
class Checksums {
  const Checksums._();

  static const provincePrefixes = {
    '11',
    '12',
    '13',
    '14',
    '15',
    '21',
    '22',
    '23',
    '31',
    '32',
    '33',
    '34',
    '35',
    '36',
    '37',
    '41',
    '42',
    '43',
    '44',
    '45',
    '46',
    '50',
    '51',
    '52',
    '53',
    '54',
    '61',
    '62',
    '63',
    '64',
    '65',
    '71',
    '81',
    '82',
  };

  static bool provinceOk(String id) =>
      id.length >= 2 && provincePrefixes.contains(id.substring(0, 2));

  /// GB 11643 checksum, real birth date, and provincial address prefix.
  static bool isCitizenId(String id) =>
      Gb11643.isValid(id) && isRealDate(id.substring(6, 14)) && provinceOk(id);

  static bool isRealDate(String ymd) {
    if (!RegExp(r'^\d{8}$').hasMatch(ymd)) return false;
    final y = int.parse(ymd.substring(0, 4));
    final m = int.parse(ymd.substring(4, 6));
    final d = int.parse(ymd.substring(6, 8));
    return isCalendarDate(y, m, d);
  }

  static bool isCalendarDate(int y, int m, int d) {
    if (m < 1 || m > 12 || d < 1) return false;
    final dt = DateTime(y, m, d);
    return dt.year == y && dt.month == m && dt.day == d;
  }

  static String formatBirth(int y, int m, int d) {
    final mm = m.toString().padLeft(2, '0');
    final dd = d.toString().padLeft(2, '0');
    return '$y 年 $mm 月 $dd 日';
  }

  static String formatDotDate(int y, int m, int d) {
    final mm = m.toString().padLeft(2, '0');
    final dd = d.toString().padLeft(2, '0');
    return '$y.$mm.$dd';
  }

  static bool luhn(String digits) {
    if (!RegExp(r'^\d{13,19}$').hasMatch(digits)) return false;
    var sum = 0;
    var alt = false;
    for (var i = digits.length - 1; i >= 0; i--) {
      var n = digits.codeUnitAt(i) - 48;
      if (alt) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
      alt = !alt;
    }
    return sum % 10 == 0;
  }

  static const _vinMap = {
    'A': 1,
    'B': 2,
    'C': 3,
    'D': 4,
    'E': 5,
    'F': 6,
    'G': 7,
    'H': 8,
    'J': 1,
    'K': 2,
    'L': 3,
    'M': 4,
    'N': 5,
    'P': 7,
    'R': 9,
    'S': 2,
    'T': 3,
    'U': 4,
    'V': 5,
    'W': 6,
    'X': 7,
    'Y': 8,
    'Z': 9,
  };

  static const _vinWeights = [8, 7, 6, 5, 4, 3, 2, 10, 0, 9, 8, 7, 6, 5, 4, 3, 2];

  /// ISO 3779 check digit. Returns false when the 17-character VIN is illegal.
  static bool vin(String raw) {
    final vin = raw.toUpperCase();
    if (!RegExp(r'^[A-HJ-NPR-Z0-9]{17}$').hasMatch(vin)) return false;
    var sum = 0;
    for (var i = 0; i < 17; i++) {
      final ch = vin[i];
      final value = int.tryParse(ch) ?? _vinMap[ch];
      if (value == null) return false;
      sum += value * _vinWeights[i];
    }
    final mod = sum % 11;
    final expected = mod == 10 ? 'X' : '$mod';
    return vin[8] == expected;
  }

  static int? _mrzValue(String ch) {
    if (ch == '<') return 0;
    final code = ch.codeUnitAt(0);
    if (code >= 48 && code <= 57) return code - 48;
    if (code >= 65 && code <= 90) return code - 55;
    return null;
  }

  static int? mrzCheck(String data) {
    const weights = [7, 3, 1];
    var sum = 0;
    for (var i = 0; i < data.length; i++) {
      final value = _mrzValue(data[i]);
      if (value == null) return null;
      sum += value * weights[i % 3];
    }
    return sum % 10;
  }

  /// ICAO 9303 TD3 line 2: document number, birth, and expiry check digits.
  static bool mrzTd3Line2(String line) {
    if (line.length < 28) return false;
    final doc = mrzCheck(line.substring(0, 9));
    final birth = mrzCheck(line.substring(13, 19));
    final expiry = mrzCheck(line.substring(21, 27));
    if (doc == null || birth == null || expiry == null) return false;
    return line[9] == '$doc' && line[19] == '$birth' && line[27] == '$expiry';
  }
}
