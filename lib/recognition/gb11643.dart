class Gb11643 {
  const Gb11643._();

  static const _weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2];
  static const _checkChars = [
    '1',
    '0',
    'X',
    '9',
    '8',
    '7',
    '6',
    '5',
    '4',
    '3',
    '2',
  ];

  static String computeCheck(String first17) {
    if (first17.length != 17 || !RegExp(r'^\d{17}$').hasMatch(first17)) {
      return '';
    }
    var sum = 0;
    for (var i = 0; i < 17; i++) {
      sum += int.parse(first17[i]) * _weights[i];
    }
    return _checkChars[sum % 11];
  }

  static bool isValidBirth(String id17) {
    if (id17.length < 14) return false;
    final y = int.tryParse(id17.substring(6, 10));
    final m = int.tryParse(id17.substring(10, 12));
    final d = int.tryParse(id17.substring(12, 14));
    if (y == null || m == null || d == null) return false;
    try {
      DateTime(y, m, d);
      return true;
    } catch (_) {
      return false;
    }
  }

  static bool isValid(String id) {
    if (!RegExp(r'^\d{17}[\dX]$').hasMatch(id)) return false;
    final body = id.substring(0, 17);
    final check = id[17];
    if (!isValidBirth(body)) return false;
    return computeCheck(body) == check;
  }

  static const _idConfusions = {
    'O': '0',
    'o': '0',
    'D': '0',
    'Q': '0',
    'q': '0',
    'I': '1',
    'l': '1',
    'Z': '2',
    'z': '2',
    'S': '5',
    's': '5',
    'G': '6',
    'b': '6',
    'B': '8',
    'g': '9',
    'x': 'X',
  };

  static String? trySingleConfusableFix(String candidate) {
    if (isValid(candidate)) return candidate;
    if (candidate.length != 18) return null;

    for (var i = 0; i < 18; i++) {
      final ch = candidate[i];
      final replacement = _idConfusions[ch];
      if (replacement == null || replacement == ch) continue;
      final tryId = candidate.replaceRange(i, i + 1, replacement);
      if (isValid(tryId)) return tryId;
    }
    return null;
  }
}
