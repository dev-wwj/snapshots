import 'dart:math' as math;
import 'dart:ui';

import '../domain/capture/capture_frames.dart';
import '../domain/record/record_models.dart';
import 'checksums.dart';
import 'confusable_normalize.dart';
import 'gb11643.dart';
import 'ocr_document.dart';
import 'plate_rules.dart';

/// Fills fixed-template slots from OCR lines. Labels are optional.
class TemplateProof {
  const TemplateProof._();

  static SnapshotRecord parse({
    required FrameTemplate? template,
    required String id,
    required OcrDocument document,
  }) {
    final lines = _readingLines(document);
    final record = switch (template) {
      FrameTemplate.idCard => _idCard(id, lines),
      FrameTemplate.household => _household(id, lines),
      FrameTemplate.passport => _passport(id, lines),
      FrameTemplate.license => _license(id, lines),
      FrameTemplate.bank => _bank(id, lines),
      FrameTemplate.social => _social(id, lines),
      FrameTemplate.vehicle => _vehicle(id, lines),
      FrameTemplate.usLicense ||
      FrameTemplate.euLicense ||
      FrameTemplate.intlLicense ||
      FrameTemplate.nationalId => _travelDocument(id, lines),
      FrameTemplate.usPlate ||
      FrameTemplate.dePlate ||
      FrameTemplate.frPlate ||
      FrameTemplate.gbPlate ||
      FrameTemplate.itPlate ||
      FrameTemplate.esPlate ||
      FrameTemplate.nlPlate ||
      FrameTemplate.sgPlate ||
      FrameTemplate.myPlate ||
      FrameTemplate.thPlate ||
      FrameTemplate.idPlate ||
      FrameTemplate.vnPlate ||
      FrameTemplate.phPlate ||
      FrameTemplate.intlPlate => _localPlate(id, lines, template!),
      FrameTemplate.blue => _plate(
        id,
        lines,
        newEnergy: false,
        color: FieldValue.bluePlate,
      ),
      FrameTemplate.yellow => _plate(
        id,
        lines,
        newEnergy: false,
        color: FieldValue.yellowPlate,
      ),
      FrameTemplate.moto => _plate(
        id,
        lines,
        newEnergy: false,
        color: FieldValue.motoPlate,
      ),
      FrameTemplate.green => _plate(
        id,
        lines,
        newEnergy: true,
        color: FieldValue.greenPlate,
      ),
      _ => _text(id, document.text),
    };
    return SnapshotRecord(
      id: record.id,
      time: record.time,
      fields: record.fields,
      warning: record.warning,
      frameId: template?.id,
    );
  }

  static List<String> _readingLines(OcrDocument document) {
    final detailed = document.detailedLines;
    final hasBoxes = detailed?.any((line) => line.box != null) ?? false;
    if (!hasBoxes) {
      return document.lines
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList(growable: false);
    }
    final items = detailed!.where((line) => line.text.trim().isNotEmpty).toList()
      ..sort((a, b) {
        final dy = (a.box?.top ?? 0).compareTo(b.box?.top ?? 0);
        if (dy != 0) return dy;
        return (a.box?.left ?? 0).compareTo(b.box?.left ?? 0);
      });
    final groups = <List<OcrLine>>[];
    for (final line in items) {
      final box = line.box;
      if (groups.isNotEmpty && box != null) {
        final prev = groups.last.last.box;
        if (prev != null && _overlapY(prev, box) >= 0.5) {
          groups.last.add(line);
          continue;
        }
      }
      groups.add([line]);
    }
    return [
      for (final group in groups)
        (group..sort((a, b) => (a.box?.left ?? 0).compareTo(b.box?.left ?? 0)))
            .map((line) => line.text.trim())
            .join(),
    ];
  }

  static double _overlapY(Rect a, Rect b) {
    final top = math.max(a.top, b.top);
    final bottom = math.min(a.bottom, b.bottom);
    final overlap = bottom - top;
    if (overlap <= 0) return 0;
    final minH = math.min(a.height, b.height);
    if (minH <= 0) return 0;
    return overlap / minH;
  }

  static SnapshotRecord _text(String id, String text) {
    return SnapshotRecord(
      id: id,
      time: RecordTime.justNow,
      fields: [RecordField(key: FieldKey.recognizedText, plain: text.trim())],
    );
  }

  static SnapshotRecord _idCard(String id, List<String> lines) {
    final compact = lines.map(_compact).where((line) => line.isNotEmpty).toList();
    final front = _frontSignal(compact, _idPortrait);
    final back = _backSignal(compact);
    if (back && !front) return _idBack(id, compact);
    if (!front && !back) {
      return _slots(
        id,
        _emptySlots(const [FieldKey.name, FieldKey.gender, FieldKey.ethnicity, FieldKey.birthDate, FieldKey.address, FieldKey.idNumber]),
        warning: true,
      );
    }
    return _idFront(id, compact, _idPortrait);
  }

  static bool _frontSignal(List<String> lines, _FrontLabels labels) {
    for (final line in lines) {
      if (_extractId(line, labels.id) != null) return true;
      if (_strip(line, const ['性别']) != line) return true;
      if (_strip(line, labels.birth) != line ||
          _strip(line, labels.name) != line ||
          _strip(line, labels.address) != line) {
        return true;
      }
      if (_birthPattern.hasMatch(line)) return true;
    }
    return false;
  }

  static bool _backSignal(List<String> lines) {
    for (final line in lines) {
      if (line.contains('签发机关') || line.contains('有效期限') || line.contains('长期')) {
        return true;
      }
      if (_periodPattern.hasMatch(line)) return true;
    }
    return false;
  }

  static SnapshotRecord _idFront(String id, List<String> rows, _FrontLabels labels) {
    final work = rows.map(_compact).where((line) => line.isNotEmpty).toList();
    var warning = false;
    _IdHit? idHit;
    var idAt = -1;
    for (var i = 0; i < work.length; i++) {
      final hit = _extractId(work[i], labels.id);
      if (hit == null) continue;
      idHit = hit;
      idAt = i;
      work[i] = hit.rest;
      if (!hit.ok) warning = true;
      break;
    }

    String? birth;
    var birthAt = -1;
    for (var i = 0; i < work.length; i++) {
      final found = _takeBirth(work[i], labels.birth);
      if (found == null) continue;
      birth = found.$1;
      birthAt = i;
      work[i] = found.$2;
      break;
    }

    String? gender;
    String? ethnicity;
    for (var i = 0; i < work.length; i++) {
      final found = _takeGenderEthnicity(work[i]);
      if (found == null) continue;
      gender = found.$1 ?? gender;
      ethnicity = found.$2 ?? ethnicity;
      work[i] = found.$3;
    }

    if (idHit != null && idHit.ok) {
      final fromId = _birthFromId(idHit.value);
      final sex = _genderFromId(idHit.value);
      if (birth == null) {
        birth = fromId;
      } else if (birth != fromId) {
        warning = true;
      }
      if (gender == null) {
        gender = sex;
      } else if (gender != sex) {
        warning = true;
      }
    }

    final name = _takeName(work, birthAt: birthAt, labels: labels.name);
    if (name == null) warning = true;
    if (gender == null || ethnicity == null || birth == null) warning = true;

    final address = _takeAddress(
      work,
      birthAt: birthAt,
      idAt: idAt,
      labels: labels.address,
    );
    if (address == null) warning = true;
    if (idHit == null) warning = true;

    return _slots(id, [
      _textSlot(FieldKey.name, name),
      _textSlot(FieldKey.gender, gender),
      _textSlot(FieldKey.ethnicity, ethnicity),
      _textSlot(FieldKey.birthDate, birth),
      _textSlot(FieldKey.address, address),
      _idSlot(idHit?.value),
    ], warning: warning);
  }

  static SnapshotRecord _idBack(String id, List<String> rows) {
    final work = [...rows];
    String? issuer;
    String? period;
    var warning = false;
    for (var i = 0; i < work.length; i++) {
      var line = work[i];
      final found = _takePeriod(line);
      if (found != null) {
        period = found.$1;
        if (!found.$2) warning = true;
        line = found.$3;
        work[i] = line;
      }
      final issuerRest = _strip(line, const ['签发机关']);
      if (issuerRest != line) {
        issuer = issuerRest;
        work[i] = '';
      }
    }
    issuer ??= _firstHan(work, min: 4, max: 30);
    if (issuer == null || period == null) warning = true;
    return _slots(id, [
      _textSlot(FieldKey.issuer, issuer),
      _textSlot(FieldKey.validPeriod, period),
    ], warning: warning);
  }

  static SnapshotRecord _household(String id, List<String> lines) {
    final front = _idFront(id, lines, _householdLabels);
    final kept = <RecordField>[];
    var warning = false;
    for (final field in front.fields) {
      if (field.key == FieldKey.ethnicity) continue;
      if (field.value == FieldValue.unrecognized) continue;
      if (field.key == FieldKey.idNumber && !Checksums.isCitizenId(field.plain)) {
        warning = true;
      }
      kept.add(field);
    }
    final relation = _labeledHan(lines, const ['户主或与户主关系', '与户主关系'], min: 1, max: 8);
    if (relation != null) {
      final nameAt = kept.indexWhere((field) => field.key == FieldKey.name);
      kept.insert(
        nameAt < 0 ? 0 : nameAt + 1,
        RecordField(key: FieldKey.householdRelation, plain: relation),
      );
    }
    return _slots(id, kept, warning: warning);
  }

  static SnapshotRecord _passport(String id, List<String> lines) {
    final mrz = lines
        .map((line) => line.toUpperCase().replaceAll(' ', ''))
        .where((line) => RegExp(r'^[A-Z0-9<]{30,44}$').hasMatch(line))
        .toList();
    if (mrz.length >= 2 && Checksums.mrzTd3Line2(mrz.last.padRight(44, '<'))) {
      final line2 = mrz.last.padRight(44, '<');
      final number = line2.substring(0, 9).replaceAll('<', '');
      final name = _mrzName(mrz[mrz.length - 2]);
      return _slots(id, [
        if (name != null) RecordField(key: FieldKey.name, plain: name),
        if (number.isNotEmpty)
          RecordField(key: FieldKey.passportNumber, plain: number),
      ]);
    }
    final name = _labeledHan(lines, const ['姓名'], min: 2, max: 20) ??
        _labeledLatin(lines, const ['NAME', 'SURNAME']);
    final number = _labeledToken(lines, const ['护照号码', 'PASSPORTNO', 'PASSPORT']);
    final warning = name == null && number == null;
    return _slots(
      id,
      [
        if (name != null) RecordField(key: FieldKey.name, plain: name),
        if (number != null) RecordField(key: FieldKey.passportNumber, plain: number),
      ],
      warning: warning,
    );
  }

  static SnapshotRecord _license(String id, List<String> lines) {
    final front = _idFront(id, lines, _licenseLabels);
    final fields = <RecordField>[];
    var warning = false;
    for (final field in front.fields) {
      if (field.key == FieldKey.ethnicity || field.key == FieldKey.address || field.key == FieldKey.gender || field.key == FieldKey.birthDate) {
        continue;
      }
      if (field.value == FieldValue.unrecognized) {
        if (field.key == FieldKey.idNumber || field.key == FieldKey.name) warning = true;
        continue;
      }
      if (field.key == FieldKey.idNumber && !Checksums.isCitizenId(field.plain)) {
        warning = true;
      }
      fields.add(field);
    }
    final period = _periodOn(lines);
    if (period == null) {
      warning = true;
    } else {
      if (!period.$2) warning = true;
      fields.add(RecordField(key: FieldKey.validPeriod, plain: period.$1));
    }
    final clazz = _labeledToken(lines, const ['准驾车型']);
    if (clazz != null) {
      fields.add(RecordField(key: FieldKey.vehicleClass, plain: clazz));
    }
    return _slots(id, fields, warning: warning);
  }

  static SnapshotRecord _bank(String id, List<String> lines) {
    final card = _extractLuhn(lines);
    final expiry = _expiry(lines);
    return _slots(
      id,
      [
        _maskedSlot(FieldKey.cardNumber, card?.value),
        _textSlot(FieldKey.expiry, expiry),
      ],
      warning: card == null || card.ok == false || expiry == null,
    );
  }

  static SnapshotRecord _social(String id, List<String> lines) {
    final front = _idFront(id, lines, _socialLabels);
    final fields = <RecordField>[];
    var warning = false;
    for (final field in front.fields) {
      if (field.key != FieldKey.name && field.key != FieldKey.idNumber) continue;
      if (field.value == FieldValue.unrecognized) continue;
      if (field.key == FieldKey.idNumber && !Checksums.isCitizenId(field.plain)) {
        warning = true;
      }
      fields.add(field);
    }
    final card = _extractLuhn(lines);
    if (card != null) {
      if (!card.ok) warning = true;
      fields.add(_maskedSlot(FieldKey.cardNumber, card.value));
    }
    return _slots(id, fields, warning: warning);
  }

  static SnapshotRecord _vehicle(String id, List<String> lines) {
    final plate = _matchPlate(lines.join(), newEnergy: null);
    final vin = _extractVin(lines);
    final fields = <RecordField>[];
    var warning = false;
    if (plate == null) {
      warning = true;
      fields.add(_textSlot(FieldKey.plateNumber, _rawPlateLine(lines)));
    } else {
      if (plate.warning) warning = true;
      fields.add(RecordField(key: FieldKey.plateNumber, plain: plate.text));
    }
    if (vin == null) {
      warning = true;
      fields.add(_textSlot(FieldKey.vin, null));
    } else {
      if (!vin.$2) warning = true;
      fields.add(RecordField(key: FieldKey.vin, plain: vin.$1));
    }
    return _slots(id, fields, warning: warning);
  }

  static SnapshotRecord _localPlate(
    String id,
    List<String> lines,
    FrameTemplate template,
  ) {
    final country = switch (template) {
      FrameTemplate.usPlate => 'US',
      FrameTemplate.dePlate => 'DE',
      FrameTemplate.frPlate => 'FR',
      FrameTemplate.gbPlate => 'GB',
      FrameTemplate.itPlate => 'IT',
      FrameTemplate.esPlate => 'ES',
      FrameTemplate.nlPlate => 'NL',
      FrameTemplate.sgPlate => 'SG',
      FrameTemplate.myPlate => 'MY',
      FrameTemplate.thPlate => 'TH',
      FrameTemplate.idPlate => 'ID',
      FrameTemplate.vnPlate => 'VN',
      FrameTemplate.phPlate => 'PH',
      _ => null,
    };
    final plate = matchLocalizedPlate(country, lines);
    if (plate.text.isEmpty) {
      return _slots(
        id,
        [
          _textSlot(FieldKey.plateNumber, null),
          const RecordField(
            key: FieldKey.note,
            plain: '请核对原文',
            value: FieldValue.checkOriginal,
          ),
        ],
        warning: true,
      );
    }
    return _slots(
      id,
      [
        RecordField(key: FieldKey.plateNumber, plain: plate.text),
        if (plate.warning)
          const RecordField(
            key: FieldKey.note,
            plain: '请核对原文',
            value: FieldValue.checkOriginal,
          ),
      ],
      warning: plate.warning,
    );
  }

  static SnapshotRecord _travelDocument(String id, List<String> lines) {
    final td1 = _td1(lines);
    if (td1 != null) return _slots(id, td1);
    final name = _labeledHan(lines, const ['姓名'], min: 2, max: 20) ??
        _labeledLatin(lines, const ['SURNAME', 'NAME']);
    final birth = _labeledDate(lines);
    final number = _labeledToken(lines, const [
      'LICENSENO',
      'LICENCE',
      'LICENSE',
      'DOCUMENTNO',
      'IDNO',
      '证件号码',
      '证件号',
      '驾驶证号',
      '身份证号',
      'DL',
    ]);
    if (name == null && birth == null && number == null) {
      return _slots(
        id,
        [
          _textSlot(FieldKey.idNumber, _rawPlateLine(lines)),
          const RecordField(
            key: FieldKey.note,
            plain: '请核对原文',
            value: FieldValue.checkOriginal,
          ),
        ],
        warning: true,
      );
    }
    return _slots(
      id,
      [
        if (name != null) RecordField(key: FieldKey.name, plain: name),
        if (birth != null) RecordField(key: FieldKey.birthDate, plain: birth),
        if (number != null) RecordField(key: FieldKey.idNumber, plain: number),
      ],
      warning: number == null,
    );
  }

  static List<RecordField>? _td1(List<String> lines) {
    final mrz = lines
        .map((line) => line.toUpperCase().replaceAll(' ', ''))
        .where((line) => RegExp(r'^[A-Z0-9<]{30}$').hasMatch(line))
        .toList();
    if (mrz.length < 3) return null;
    final name = mrz[mrz.length - 3]
        .substring(5)
        .replaceAll('<', ' ')
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ');
    final number = mrz[mrz.length - 2].substring(0, 9).replaceAll('<', '');
    if (name.isEmpty && number.isEmpty) return null;
    return [
      if (name.isNotEmpty) RecordField(key: FieldKey.name, plain: name),
      if (number.isNotEmpty) RecordField(key: FieldKey.idNumber, plain: number),
    ];
  }

  static String? _labeledDate(List<String> lines) {
    const labels = ['DATEOFBIRTH', 'DOB', 'BIRTH', '出生日期', '出生'];
    final date = RegExp(r'\d{4}[-/]\d{2}[-/]\d{2}|\d{2}[-/]\d{2}[-/]\d{4}');
    for (final line in lines) {
      final compact = line.toUpperCase().replaceAll(' ', '');
      if (!labels.any(compact.contains)) continue;
      final match = date.firstMatch(line);
      if (match != null) return match.group(0);
    }
    return null;
  }

  static SnapshotRecord _plate(
    String id,
    List<String> lines, {
    required bool newEnergy,
    required FieldValue color,
  }) {
    final plate = _matchPlate(lines.join('\n'), newEnergy: newEnergy);
    if (plate == null) {
      return _slots(
        id,
        [
          _textSlot(FieldKey.plateNumber, _rawPlateLine(lines)),
          RecordField(
            key: FieldKey.note,
            plain: '请核对原文',
            value: FieldValue.checkOriginal,
          ),
        ],
        warning: true,
      );
    }
    return _slots(
      id,
      [
        RecordField(key: FieldKey.plateNumber, plain: plate.text),
        RecordField(key: FieldKey.plateColor, plain: '', value: color),
      ],
      warning: plate.warning,
    );
  }

  static SnapshotRecord _slots(
    String id,
    List<RecordField> fields, {
    bool warning = false,
  }) {
    return SnapshotRecord(
      id: id,
      time: RecordTime.justNow,
      fields: fields,
      warning: warning,
    );
  }

  static List<RecordField> _emptySlots(List<FieldKey> keys) =>
      [for (final key in keys) _textSlot(key, null)];

  static RecordField _textSlot(FieldKey key, String? plain) {
    if (plain == null || plain.isEmpty) {
      return RecordField(key: key, plain: '', value: FieldValue.unrecognized);
    }
    return RecordField(key: key, plain: plain);
  }

  static RecordField _idSlot(String? plain) {
    if (plain == null || plain.isEmpty) {
      return const RecordField(
        key: FieldKey.idNumber,
        plain: '',
        value: FieldValue.unrecognized,
      );
    }
    return RecordField(
      key: FieldKey.idNumber,
      plain: plain,
      masked: _mask(plain),
      maskBadge: true,
    );
  }

  static RecordField _maskedSlot(FieldKey key, String? plain) {
    if (plain == null || plain.isEmpty) {
      return RecordField(key: key, plain: '', value: FieldValue.unrecognized);
    }
    return RecordField(
      key: key,
      plain: plain,
      masked: _mask(plain),
      maskBadge: true,
    );
  }

  static String _mask(String number) {
    if (number.length < 8) return number;
    return '${number.substring(0, 4)}${'•' * 8}${number.substring(number.length - 4)}';
  }

  static String _compact(String line) => line.replaceAll(RegExp(r'\s+'), '');

  static final _birthPattern = RegExp(r'(\d{4})年(\d{1,2})月(\d{1,2})日');
  static final _periodPattern = RegExp(
    r'(\d{4})[.\-/年](\d{1,2})[.\-/月](\d{1,2})日?[-~至到](长期|(\d{4})[.\-/年](\d{1,2})[.\-/月](\d{1,2})日?)',
  );

  static const _ethnicities = {
    '汉',
    '蒙古',
    '回',
    '藏',
    '维吾尔',
    '苗',
    '彝',
    '壮',
    '布依',
    '朝鲜',
    '满',
    '侗',
    '瑶',
    '白',
    '土家',
    '哈尼',
    '哈萨克',
    '傣',
    '黎',
    '傈僳',
    '佤',
    '畲',
    '高山',
    '拉祜',
    '水',
    '东乡',
    '纳西',
    '景颇',
    '柯尔克孜',
    '土',
    '达斡尔',
    '仫佬',
    '羌',
    '布朗',
    '撒拉',
    '毛南',
    '仡佬',
    '锡伯',
    '阿昌',
    '普米',
    '塔吉克',
    '怒',
    '乌孜别克',
    '俄罗斯',
    '鄂温克',
    '德昂',
    '保安',
    '裕固',
    '京',
    '塔塔尔',
    '独龙',
    '鄂伦春',
    '赫哲',
    '门巴',
    '珞巴',
    '基诺',
  };

  static _IdHit? _extractId(String line, List<String> labels) {
    var compact = _strip(line, labels);
    compact = _mapIdChars(compact);
    final match = RegExp(r'\d{17}[\dX]').firstMatch(compact);
    if (match == null) return null;
    final raw = match.group(0)!;
    final fixed = Checksums.isCitizenId(raw)
        ? raw
        : Gb11643.trySingleConfusableFix(raw);
    final value = fixed ?? raw;
    final ok = fixed != null && Checksums.isCitizenId(fixed);
    final rest = compact.replaceFirst(raw, '');
    return _IdHit(value, ok, _hanRest(rest));
  }

  static String _mapIdChars(String input) {
    final buffer = StringBuffer();
    for (var i = 0; i < input.length; i++) {
      final ch = input[i];
        if (ch == 'x' || ch == 'X') {
        buffer.write('X');
        continue;
      }
      buffer.write(switch (ch) {
        'O' || 'o' || 'D' || 'Q' || 'q' => '0',
        'I' || 'l' || '|' => '1',
        'Z' || 'z' => '2',
        'S' || 's' => '5',
        'G' || 'b' => '6',
        'B' => '8',
        'g' => '9',
        _ => ch,
      });
    }
    return buffer.toString();
  }

  static (String, String)? _takeBirth(String line, List<String> labels) {
    var compact = _strip(line, labels);
    final match = _birthPattern.firstMatch(compact);
    if (match == null) return null;
    final y = int.parse(match.group(1)!);
    final m = int.parse(match.group(2)!);
    final d = int.parse(match.group(3)!);
    if (!Checksums.isCalendarDate(y, m, d)) return null;
    final rest = compact.replaceFirst(match.group(0)!, '');
    return (Checksums.formatBirth(y, m, d), _hanRest(rest));
  }

  static (String?, String?, String)? _takeGenderEthnicity(String line) {
    final match = RegExp(r'(男|女)').firstMatch(line);
    if (match == null) return null;
    final prefix = line.substring(0, match.start);
    if (prefix.isNotEmpty && !_nearLabel(prefix, '性别')) return null;
    final rest = line.substring(match.end);
    final ethnicity = _ethnicityAfter(rest);
    if (prefix.isEmpty && ethnicity == null && line.length > 2) return null;
    return (match.group(1), ethnicity, '');
  }

  static String? _ethnicityAfter(String rest) {
    if (rest.isEmpty) return null;
    String? word;
    for (final item in _ethnicities) {
      final withSuffix = rest.endsWith('$item族');
      final plain = rest.endsWith(item);
      if (!withSuffix && !plain) continue;
      if (word == null || item.length > word.length) word = item;
    }
    if (word == null) return null;
    final label = rest.endsWith('$word族')
        ? rest.substring(0, rest.length - word.length - 1)
        : rest.substring(0, rest.length - word.length);
    if (label.isNotEmpty && !_nearLabel(label, '民族')) return null;
    return word;
  }

  static String? _takeName(
    List<String> rows, {
    required int birthAt,
    required List<String> labels,
  }) {
    final labeled = <String>[];
    final plain = <int>[];
    for (var i = 0; i < rows.length; i++) {
      final line = rows[i];
      if (line.isEmpty) continue;
      final name = _nameValue(line, labels);
      if (name == null) continue;
      final isLabeled = _strip(line, labels) != line;
      if (birthAt >= 0 && i >= birthAt && !isLabeled) continue;
      if (isLabeled) {
        labeled.add(name);
        rows[i] = '';
      } else {
        plain.add(i);
      }
    }
    if (labeled.length == 1) return labeled.single;
    if (labeled.length > 1) return null;
    if (plain.length == 1) {
      final name = _nameValue(rows[plain.single], labels)!;
      rows[plain.single] = '';
      return name;
    }
    return null;
  }

  static String? _nameValue(String line, List<String> labels) {
    final stripped = _strip(line, labels);
    if (RegExp(r'^[\u4e00-\u9fff·]{2,8}$').hasMatch(stripped)) return stripped;
    return null;
  }

  static String? _takeAddress(
    List<String> rows, {
    required int birthAt,
    required int idAt,
    required List<String> labels,
  }) {
    final parts = <String>[];
    if (birthAt >= 0 && idAt > birthAt) {
      for (var i = birthAt; i < idAt; i++) {
        final piece = _strip(rows[i], labels);
        if (_hanRest(piece).isNotEmpty) parts.add(_hanRest(piece));
        rows[i] = '';
      }
    } else {
      final start = rows.indexWhere((line) => labels.any(line.contains));
      if (start < 0) return null;
      for (var i = start; i < rows.length; i++) {
        if (i == idAt) break;
        final piece = _hanRest(_strip(rows[i], labels));
        if (piece.isEmpty) continue;
        if (piece.contains('签发机关') || piece.contains('有效期限')) break;
        parts.add(piece);
      }
    }
    if (parts.isEmpty) return null;
    return parts.join();
  }

  static (String, bool)? _periodOn(List<String> lines) {
    for (final line in lines) {
      final found = _takePeriod(_compact(line));
      if (found != null) return (found.$1, found.$2);
    }
    return null;
  }

  static (String, bool, String)? _takePeriod(String line) {
    final match = _periodPattern.firstMatch(_compact(line));
    if (match == null) return null;
    final y1 = int.parse(match.group(1)!);
    final m1 = int.parse(match.group(2)!);
    final d1 = int.parse(match.group(3)!);
    if (!Checksums.isCalendarDate(y1, m1, d1)) return null;
    final start = Checksums.formatDotDate(y1, m1, d1);
    final tail = match.group(4)!;
    if (tail == '长期') {
      return ('$start-长期', true, '');
    }
    final y2 = int.parse(match.group(5)!);
    final m2 = int.parse(match.group(6)!);
    final d2 = int.parse(match.group(7)!);
    final ok = Checksums.isCalendarDate(y2, m2, d2) && !DateTime(y1, m1, d1).isAfter(DateTime(y2, m2, d2));
    final end = Checksums.formatDotDate(y2, m2, d2);
    return ('$start-$end', ok, '');
  }

  static String? _birthFromId(String id) {
    final y = int.parse(id.substring(6, 10));
    final m = int.parse(id.substring(10, 12));
    final d = int.parse(id.substring(12, 14));
    return Checksums.formatBirth(y, m, d);
  }

  static String _genderFromId(String id) {
    final n = int.parse(id[16]);
    return n.isOdd ? '男' : '女';
  }

  static String? _firstHan(List<String> rows, {required int min, required int max}) {
    for (final row in rows) {
      final han = _hanRest(row);
      if (han.length >= min && han.length <= max) return han;
    }
    return null;
  }

  static String? _labeledHan(List<String> lines, List<String> labels, {required int min, required int max}) {
    for (final line in lines) {
      final compact = _compact(line);
      if (!labels.any(compact.contains)) continue;
      final value = _hanRest(_strip(compact, labels));
      if (value.length >= min && value.length <= max) return value;
    }
    return null;
  }

  static String? _labeledLatin(List<String> lines, List<String> labels) {
    for (final line in lines) {
      final upper = line.toUpperCase().replaceAll(' ', '');
      for (final label in labels) {
        final at = upper.indexOf(label);
        if (at < 0) continue;
        final value = upper.substring(at + label.length).replaceAll(RegExp(r'[^A-Z]'), '');
        if (value.length >= 2) return value;
      }
    }
    return null;
  }

  static String? _labeledToken(List<String> lines, List<String> labels) {
    for (final line in lines) {
      final compact = _compact(line).toUpperCase();
      for (final label in labels) {
        final at = compact.indexOf(label.toUpperCase());
        if (at < 0) continue;
        final value = compact.substring(at + label.length).replaceAll(RegExp(r'[^A-Z0-9]'), '');
        if (value.isNotEmpty) return value;
      }
    }
    return null;
  }

  static String? _mrzName(String line) {
    final cleaned = line.toUpperCase().replaceAll(' ', '');
    final body = cleaned.startsWith('P<') && cleaned.length > 5 ? cleaned.substring(5) : cleaned;
    final name = body.replaceAll('<', ' ').trim();
    if (name.length < 2) return null;
    return name.replaceAll(RegExp(r'\s+'), ' ');
  }

  static _CardHit? _extractLuhn(List<String> lines) {
    String? fallback;
    for (final line in lines) {
      final mapped = _compact(line);
      for (final match in RegExp(r'\d{13,19}').allMatches(mapped)) {
        final digits = match.group(0)!;
        if (digits.length == 18) continue;
        if (Checksums.luhn(digits)) return _CardHit(digits, true);
        fallback ??= digits;
      }
    }
    if (fallback == null) return null;
    return _CardHit(fallback, false);
  }

  static String? _expiry(List<String> lines) {
    for (final line in lines) {
      final compact = _strip(_compact(line), const ['有效期', 'VALIDTHRU']);
      final match = RegExp(r'(0[1-9]|1[0-2])[/\-年](\d{2})').firstMatch(compact);
      if (match == null) continue;
      return '${match.group(1)}/${match.group(2)}';
    }
    return null;
  }

  static (String, bool)? _extractVin(List<String> lines) {
    final blob = lines.map((line) => line.toUpperCase().replaceAll(RegExp(r'\s+'), '')).join();
    final stripped = blob.replaceAll('车辆识别代号', '').replaceAll('VIN', '');
    final match = RegExp(r'[A-HJ-NPR-Z0-9]{17}').firstMatch(stripped);
    if (match == null) return null;
    final vin = match.group(0)!;
    return (vin, Checksums.vin(vin));
  }

  static _PlateHit? _matchPlate(String text, {required bool? newEnergy}) {
    final loose = RegExp(
      r'[京津沪渝冀豫云辽黑湘皖鲁新苏浙赣鄂桂甘晋蒙陕吉闽贵粤青藏川宁琼使领][A-Za-z0-9]{6,7}',
    );
    final match = loose.firstMatch(
      text.replaceAll(ConfusableNormalize.plateSeparators, ''),
    );
    if (match == null) return null;
    final normalized = ConfusableNormalize.compactPlate(match.group(0)!);
    final green = RegExp(
      r'^[京津沪渝冀豫云辽黑湘皖鲁新苏浙赣鄂桂甘晋蒙陕吉闽贵粤青藏川宁琼使领][A-Z](?:[DF][A-HJ-NP-Z0-9]{5}|[A-HJ-NP-Z0-9]{5}[DF])$',
    );
    final blue = RegExp(
      r'^[京津沪渝冀豫云辽黑湘皖鲁新苏浙赣鄂桂甘晋蒙陕吉闽贵粤青藏川宁琼使领][A-Z][A-HJ-NP-Z0-9]{5}$',
    );
    final isGreen = green.hasMatch(normalized);
    final isBlue = blue.hasMatch(normalized);
    if (!isGreen && !isBlue) return null;
    final accepted = switch (newEnergy) {
      true => isGreen,
      false => isBlue,
      null => true,
    };
    return _PlateHit(
      '${normalized.substring(0, 2)}·${normalized.substring(2)}',
      warning: !accepted,
    );
  }

  /// OCR that is not a mainland plate. Colons become the separator dot.
  /// Letter and digit swaps are not applied.
  static String? _rawPlateLine(List<String> lines) {
    String? best;
    var bestScore = 0;
    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      final score = trimmed
          .replaceAll(RegExp(r'[^0-9A-Za-z\u4e00-\u9fff]'), '')
          .length;
      if (score <= bestScore) continue;
      bestScore = score;
      best = trimmed;
    }
    if (best == null) return null;
    return best.replaceAll(':', '·').replaceAll('：', '·');
  }

  static String _strip(String line, List<String> labels) {
    final s = _compact(line);
    final sorted = [...labels]..sort((a, b) => b.length.compareTo(a.length));
    for (final label in sorted) {
      final compact = _compact(label);
      if (s.startsWith(compact)) return s.substring(compact.length);
    }
    String? best;
    var bestLen = -1;
    for (final label in sorted) {
      final compact = _compact(label);
      for (final len in [compact.length, compact.length - 1]) {
        if (len <= 0 || len >= s.length) continue;
        if (!_matchesLabel(s.substring(0, len), compact)) continue;
        if (len > bestLen) {
          bestLen = len;
          best = s.substring(len);
        }
      }
    }
    return best ?? s;
  }

  /// One wrong glyph in a label, or the first glyph dropped.
  /// The last glyph must still match, so a value that merely starts like
  /// the label is left alone.
  static bool _matchesLabel(String text, String label) {
    if (text == label) return true;
    if (text.length == label.length - 1 &&
        label.length >= 2 &&
        text == label.substring(1)) {
      return true;
    }
    if (text.length != label.length || text.isEmpty) return false;
    if (text[text.length - 1] != label[label.length - 1]) return false;
    var diff = 0;
    for (var i = 0; i < text.length - 1; i++) {
      if (text[i] != label[i]) diff++;
    }
    final allowed = label.length <= 3 ? 1 : 2;
    return diff >= 1 && diff <= allowed;
  }

  /// Label window already bounded by a value such as 男/女.
  static bool _nearLabel(String text, String label) {
    if (text == label || _matchesLabel(text, label)) return true;
    if (text.length != label.length) return false;
    var diff = 0;
    for (var i = 0; i < text.length; i++) {
      if (text[i] != label[i]) diff++;
    }
    return diff == 1;
  }

  static String _hanRest(String line) {
    return line.replaceAll(RegExp(r'[^\u4e00-\u9fff0-9]'), '');
  }
}

class _FrontLabels {
  const _FrontLabels({
    required this.name,
    required this.birth,
    required this.address,
    required this.id,
  });

  final List<String> name;
  final List<String> birth;
  final List<String> address;
  final List<String> id;
}

const _idPortrait = _FrontLabels(
  name: ['姓名'],
  birth: ['出生'],
  address: ['住址', '地址'],
  id: ['公民身份号码', '公民身份证号', '身份号码', '身份证号码', '身份证号'],
);

const _householdLabels = _FrontLabels(
  name: ['姓名'],
  birth: ['出生'],
  address: ['住址', '地址'],
  id: ['公民身份号码', '公民身份证号', '身份号码', '身份证号'],
);

const _licenseLabels = _FrontLabels(
  name: ['姓名'],
  birth: ['出生'],
  address: ['住址'],
  id: ['证号', '身份证号', '公民身份号码'],
);

const _socialLabels = _FrontLabels(
  name: ['姓名'],
  birth: ['出生'],
  address: ['住址'],
  id: ['公民身份号码', '社会保障号码', '身份证号'],
);

class _IdHit {
  const _IdHit(this.value, this.ok, this.rest);
  final String value;
  final bool ok;
  final String rest;
}

class _CardHit {
  const _CardHit(this.value, this.ok);
  final String value;
  final bool ok;
}

class _PlateHit {
  const _PlateHit(this.text, {required this.warning});
  final String text;
  final bool warning;
}
