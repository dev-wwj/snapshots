import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snapshots/domain/capture/capture_country.dart';
import 'package:snapshots/domain/capture/capture_frames.dart';
import 'package:snapshots/domain/record/field_key.dart';
import 'package:snapshots/domain/record/record_models.dart';
import 'package:snapshots/recognition/field_parser.dart';
import 'package:snapshots/recognition/ocr_document.dart';

import 'provider_scope.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await initTestRepository();
  });

  test('跟随系统使用国家码，选定的码优先', () {
    expect(
      resolveCaptureCountry(
        preference: null,
        systemLocale: const Locale('en', 'US'),
        appLanguageCode: 'zh',
      ),
      'US',
    );
    expect(
      resolveCaptureCountry(
        preference: 'CN',
        systemLocale: const Locale('en', 'US'),
        appLanguageCode: 'en',
      ),
      'CN',
    );
    expect(
      resolveCaptureCountry(
        preference: null,
        systemLocale: const Locale('en'),
        appLanguageCode: 'zh',
      ),
      'CN',
    );
    expect(
      resolveCaptureCountry(
        preference: null,
        systemLocale: const Locale('en'),
        appLanguageCode: 'en',
      ),
      isNull,
    );
  });

  test('目录按国家码切换，中国保持身份证和蓝牌', () {
    expect(certificateFrameIds('CN').first, 'id-card');
    expect(plateFrameIds('CN'), ['blue', 'green', 'yellow', 'moto']);
    expect(certificateFrameIds('US'), ['us-license', 'passport']);
    expect(plateFrameIds('US'), ['us-plate']);
    expect(certificateFrameIds('DE'), ['passport', 'eu-license']);
    expect(plateFrameIds('SG'), ['sg-plate']);
    expect(
      certificateFrameIds('JP'),
      ['passport', 'national-id', 'intl-license'],
    );
    expect(plateFrameIds('HK'), ['intl-plate']);
    expect(
      framesIn(FrameGroup.file, const [], country: 'US')
          .map((frame) => frame.id),
      contains('a4'),
    );
  });

  test('美国号牌校正，其它国家保留原文', () {
    final us = FieldParser.parse(
      template: FrameTemplate.usPlate,
      id: 'us',
      document: const OcrDocument(lines: ['ABC1234']),
    );
    expect(us.warning, isFalse);
    expect(_plain(us, FieldKey.plateNumber), 'ABC1234');

    final digit = FieldParser.parse(
      template: FrameTemplate.usPlate,
      id: 'us2',
      document: const OcrDocument(lines: ['ABCO234']),
    );
    expect(_plain(digit, FieldKey.plateNumber), 'ABC0234');

    final de = FieldParser.parse(
      template: FrameTemplate.dePlate,
      id: 'de',
      document: const OcrDocument(lines: ['B AB 1234']),
    );
    expect(de.warning, isFalse);
    expect(_plain(de, FieldKey.plateNumber), 'B AB 1234');

    final sg = FieldParser.parse(
      template: FrameTemplate.sgPlate,
      id: 'sg',
      document: const OcrDocument(lines: ['SBA1234A']),
    );
    expect(sg.warning, isFalse);
    expect(_plain(sg, FieldKey.plateNumber), 'SBA1234A');

    final japan = FieldParser.parse(
      template: FrameTemplate.intlPlate,
      id: 'jp',
      document: const OcrDocument(lines: ['品川 300']),
    );
    expect(japan.warning, isTrue);
    expect(_plain(japan, FieldKey.plateNumber), '品川 300');
    expect(
      japan.fields.firstWhere((field) => field.key == FieldKey.plateNumber).value,
      isNot(FieldValue.unrecognized),
    );
  });

  test('已保存的中国身份证不随当前国家重解析', () {
    final record = FieldParser.parse(
      template: FrameTemplate.idCard,
      id: 'cn',
      document: const OcrDocument(lines: ['姓名张三', '110101199001011234']),
    );
    expect(record.frameId, 'id-card');
    expect(record.fields.any((field) => field.key == FieldKey.name), isTrue);
  });

  test('美国驾照取姓名和证件号，对不上则保留原文', () {
    final parsed = FieldParser.parse(
      template: FrameTemplate.usLicense,
      id: 'dl',
      document: const OcrDocument(
        lines: ['NAME JOHN', 'DOB 1990-01-02', 'DL D1234567'],
      ),
    );
    expect(_plain(parsed, FieldKey.name), 'JOHN');
    expect(_plain(parsed, FieldKey.birthDate), '1990-01-02');
    expect(_plain(parsed, FieldKey.idNumber), 'D1234567');

    final raw = FieldParser.parse(
      template: FrameTemplate.usLicense,
      id: 'raw',
      document: const OcrDocument(lines: ['CALIFORNIA DRIVER LICENSE']),
    );
    expect(raw.warning, isTrue);
    expect(_plain(raw, FieldKey.idNumber), 'CALIFORNIA DRIVER LICENSE');
  });

  testWidgets('设置可以选择 ISO 国家码，默认跟随系统', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      pumpableApp(
        locale: const Locale('zh'),
        systemLocale: const Locale('en', 'US'),
        desktop: false,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('国家'), 200);
    expect(find.text('跟随系统 · 美国'), findsOneWidget);

    await tester.tap(find.text('国家'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'US');
    await tester.pumpAndSettle();
    expect(find.text('US'), findsWidgets);
    await tester.enterText(find.byType(TextField), '中国');
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate((widget) => widget is Text && widget.data == '中国'),
    );
    await tester.pumpAndSettle();
    expect(find.text('跟随系统 · 美国'), findsNothing);
    expect(find.text('中国'), findsOneWidget);

    await tester.tap(find.text('拍摄'));
    await tester.pumpAndSettle();
    expect(find.text('身份证'), findsOneWidget);
  });
}

String _plain(SnapshotRecord record, FieldKey key) {
  return record.fields.firstWhere((field) => field.key == key).plain;
}
