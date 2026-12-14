import 'package:flutter_test/flutter_test.dart';
import 'package:snapshots/domain/capture/capture_frames.dart';
import 'package:snapshots/domain/record/record_models.dart';
import 'package:snapshots/recognition/field_parser.dart';
import 'package:snapshots/recognition/ocr_document.dart';

void main() {
  test('plate accepts O as digit body after letter normalization', () {
    final record = FieldParser.parse(
      template: FrameTemplate.blue,
      id: 'p',
      document: const OcrDocument(lines: ['京0A3456']),
    );
    expect(record.warning, isFalse);
    expect(record.fields.first.plain, contains('京D'));
  });

  test('certificate fixes O in id number before match', () {
    final record = FieldParser.parse(
      template: FrameTemplate.idCard,
      id: 'c',
      document: const OcrDocument(
        lines: ['姓名张三', '110101199OO3011234'],
      ),
    );
    expect(record.fields.any((f) => f.key == FieldKey.idNumber), isTrue);
    final number = record.fields.firstWhere((f) => f.key == FieldKey.idNumber);
    expect(number.plain.contains('O'), isFalse);
  });

  test('plate number is taken from the full text', () {
    final record = FieldParser.parse(
      template: FrameTemplate.blue,
      id: 'p',
      document: const OcrDocument(lines: ['京A12345']),
    );
    expect(record.template, FrameTemplate.blue);
    expect(record.warning, isFalse);
    expect(record.fields.first.plain, '京A·12345');
  });

  test('certificate uses the name line and the 18-digit number', () {
    final record = FieldParser.parse(
      template: FrameTemplate.idCard,
      id: 'c',
      document: const OcrDocument(
        lines: [
          '姓名张三',
          '性别女民族汉',
          '出生1949年12月31日',
          '住址北京市朝阳区',
          '朝阳门外大街1号',
          '11010519491231002X',
        ],
      ),
    );
    expect(record.warning, isFalse);
    expect(record.fields.firstWhere((f) => f.key == FieldKey.name).plain, '张三');
    final number = record.fields.firstWhere((f) => f.key == FieldKey.idNumber);
    expect(number.plain, '11010519491231002X');
    expect(number.masked, '1101••••••••002X');
    expect(
      record.fields.firstWhere((f) => f.key == FieldKey.address).plain,
      '北京市朝阳区朝阳门外大街1号',
    );
  });

  test('empty text keeps the low-confidence note', () {
    final record = FieldParser.parse(
      template: FrameTemplate.a4,
      id: 't',
      document: const OcrDocument(lines: ['  ']),
    );
    expect(record.warning, isTrue);
    expect(record.fields.single.value, FieldValue.checkOriginal);
    expect(record.fields.single.plain.contains('张三'), isFalse);
  });

  test('missing text engine explains that recognition is unavailable', () {
    final record = FieldParser.unavailable(template: FrameTemplate.a4, id: 'u');
    expect(record.warning, isTrue);
    expect(record.fields.single.value, FieldValue.ocrUnavailable);
  });
}
