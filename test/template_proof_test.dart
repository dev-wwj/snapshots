import 'package:flutter_test/flutter_test.dart';
import 'package:snapshots/domain/capture/capture_frames.dart';
import 'package:snapshots/domain/record/record_models.dart';
import 'package:snapshots/recognition/confusable_normalize.dart';
import 'package:snapshots/recognition/field_parser.dart';
import 'package:snapshots/recognition/gb11643.dart';
import 'package:snapshots/recognition/ocr_document.dart';

void main() {
  const femaleId = '11010519491231002X';

  test('id card front fills slots when labels are missing', () {
    final record = FieldParser.parse(
      template: FrameTemplate.idCard,
      id: 'c',
      document: const OcrDocument(
        lines: [
          '张三',
          '女汉',
          '1949年12月31日',
          '北京市朝阳区朝阳门外大街1号',
          femaleId,
        ],
      ),
    );
    expect(record.warning, isFalse);
    expect(_plain(record, FieldKey.name), '张三');
    expect(_plain(record, FieldKey.gender), '女');
    expect(_plain(record, FieldKey.ethnicity), '汉');
    expect(_plain(record, FieldKey.birthDate), '1949 年 12 月 31 日');
    expect(_plain(record, FieldKey.address), '北京市朝阳区朝阳门外大街1号');
    expect(_plain(record, FieldKey.idNumber), femaleId);
  });

  test('label glyphs one off the template word are stripped', () {
    const body = '11010519491231001';
    final number = '$body${Gb11643.computeCheck(body)}';
    final record = FieldParser.parse(
      template: FrameTemplate.idCard,
      id: 'c',
      document: ConfusableNormalize.forTemplate(
        FrameTemplate.idCard,
        OcrDocument(
          lines: [
            '娃名张三',
            '性另男民旗汉',
            'B生1949年12月31日',
            '住北京市朝阳区',
            number,
          ],
        ),
      ),
    );
    expect(record.warning, isFalse);
    expect(_plain(record, FieldKey.name), '张三');
    expect(_plain(record, FieldKey.gender), '男');
    expect(_plain(record, FieldKey.ethnicity), '汉');
    expect(_plain(record, FieldKey.birthDate), '1949 年 12 月 31 日');
    expect(_plain(record, FieldKey.address), '住北京市朝阳区');

    final bank = FieldParser.parse(
      template: FrameTemplate.bank,
      id: 'b',
      document: const OcrDocument(lines: ['娃名张三']),
    );
    expect(bank.fields.any((field) => field.key == FieldKey.name), isFalse);
  });

  test('glued label and value still split', () {
    final record = FieldParser.parse(
      template: FrameTemplate.idCard,
      id: 'c',
      document: const OcrDocument(
        lines: [
          '姓名张三',
          '性别女民族汉',
          '出生1949年12月31日',
          '住址北京市朝阳区朝阳门外大街1号',
          '公民身份号码$femaleId',
        ],
      ),
    );
    expect(record.warning, isFalse);
    expect(_plain(record, FieldKey.name), '张三');
    expect(_plain(record, FieldKey.birthDate), '1949 年 12 月 31 日');
    expect(_plain(record, FieldKey.idNumber), femaleId);
  });

  test('printed sex that disagrees with the id is kept and flagged', () {
    final record = FieldParser.parse(
      template: FrameTemplate.idCard,
      id: 'c',
      document: const OcrDocument(
        lines: [
          '姓名张三',
          '性别男民族汉',
          '出生1949年12月31日',
          '住址北京市朝阳区',
          femaleId,
        ],
      ),
    );
    expect(record.warning, isTrue);
    expect(_plain(record, FieldKey.gender), '男');
  });

  test('id card back normalizes a long-term validity and skips GB 11643', () {
    final record = FieldParser.parse(
      template: FrameTemplate.idCard,
      id: 'c',
      document: const OcrDocument(
        lines: [
          '签发机关北京市公安局朝阳分局',
          '有效期限2020.01.01-长期',
        ],
      ),
    );
    expect(record.warning, isFalse);
    expect(_plain(record, FieldKey.issuer), '北京市公安局朝阳分局');
    expect(_plain(record, FieldKey.validPeriod), '2020.01.01-长期');
    expect(record.fields.any((field) => field.key == FieldKey.idNumber), isFalse);
  });

  test('bank card uses Luhn and the same digits are not an id number', () {
    const card = '4111111111111111';
    final bank = FieldParser.parse(
      template: FrameTemplate.bank,
      id: 'b',
      document: const OcrDocument(lines: [card, '08/30']),
    );
    expect(_plain(bank, FieldKey.cardNumber), card);
    expect(_plain(bank, FieldKey.expiry), '08/30');
    expect(bank.warning, isFalse);

    final idCard = FieldParser.parse(
      template: FrameTemplate.idCard,
      id: 'c',
      document: const OcrDocument(lines: [card, '08/30']),
    );
    expect(
      idCard.fields.where((field) => field.key == FieldKey.idNumber).single.value,
      FieldValue.unrecognized,
    );
  });

  test('green plate accepts the new-energy pattern and blue keeps it with a warning', () {
    const lines = ['京AD12345'];
    final green = FieldParser.parse(
      template: FrameTemplate.green,
      id: 'g',
      document: const OcrDocument(lines: lines),
    );
    expect(green.warning, isFalse);
    expect(_plain(green, FieldKey.plateNumber), '京A·D12345');

    final blue = FieldParser.parse(
      template: FrameTemplate.blue,
      id: 'b',
      document: const OcrDocument(lines: lines),
    );
    expect(blue.warning, isTrue);
    expect(_plain(blue, FieldKey.plateNumber), '京A·D12345');
    expect(
      blue.fields.firstWhere((field) => field.key == FieldKey.plateNumber).value,
      isNot(FieldValue.unrecognized),
    );
  });

  test('colon separators still match a mainland plate', () {
    for (final line in ['京A:12345', '京A：12345']) {
      final record = FieldParser.parse(
        template: FrameTemplate.blue,
        id: 'p',
        document: OcrDocument(lines: [line]),
      );
      expect(record.warning, isFalse);
      expect(_plain(record, FieldKey.plateNumber), '京A·12345');
    }
  });

  test('non-mainland plates keep the original OCR line', () {
    final hongKong = FieldParser.parse(
      template: FrameTemplate.blue,
      id: 'hk',
      document: const OcrDocument(lines: ['说明', 'AB1234']),
    );
    expect(hongKong.warning, isTrue);
    expect(_plain(hongKong, FieldKey.plateNumber), 'AB1234');
    expect(
      hongKong.fields.firstWhere((field) => field.key == FieldKey.plateNumber).value,
      isNot(FieldValue.unrecognized),
    );

    final crossBorder = FieldParser.parse(
      template: FrameTemplate.blue,
      id: 'yz',
      document: const OcrDocument(lines: ['粤Z1234港']),
    );
    expect(crossBorder.warning, isTrue);
    expect(_plain(crossBorder, FieldKey.plateNumber), '粤Z1234港');

    final colon = FieldParser.parse(
      template: FrameTemplate.blue,
      id: 'sep',
      document: const OcrDocument(lines: ['AB:1234']),
    );
    expect(_plain(colon, FieldKey.plateNumber), 'AB·1234');
    expect(colon.warning, isTrue);
  });
}

String _plain(SnapshotRecord record, FieldKey key) {
  return record.fields.firstWhere((field) => field.key == key).plain;
}
