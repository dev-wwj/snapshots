import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snapshots/application/providers/record_store_provider.dart';
import 'package:snapshots/domain/capture/capture_frames.dart';
import 'package:snapshots/presentation/features/capture/scan_matrix.dart';
import 'package:snapshots/presentation/features/capture/shutter_button.dart';

import 'provider_scope.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await initTestRepository();
  });

  testWidgets('拍摄页不展示扫描点阵', (tester) async {
    _usePhone(tester);

    await tester.pumpWidget(
      pumpableApp(locale: const Locale('zh'), desktop: false),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ScanMatrix), findsNothing);
  });

  testWidgets('手动识别并保存后，记录列表多一条', (tester) async {
    _usePhone(tester);

    await tester.pumpWidget(
      pumpableApp(
        locale: const Locale('zh'),
        desktop: false,
        recognitionDelay: Duration.zero,
        pickPhoto: ({required bool camera}) async => 'sample',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('相册'), findsOneWidget);
    await tester.tap(find.text('证件'));
    await tester.pumpAndSettle();
    await tester.tap(_captureButton());
    await tester.pumpAndSettle();

    expect(find.text('开始识别'), findsOneWidget);
    await tester.tap(find.text('开始识别'));
    await tester.pump();
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('查看详情'), findsOneWidget);
    expect(find.byTooltip('返回'), findsNothing);
    final store = readStoreEngine(tester);
    expect(store.records, hasLength(4));
    expect(store.records.first.fields.first.plain, '张三');

    await tester.tap(find.text('查看详情'));
    await tester.pumpAndSettle();
    expect(find.text('张三'), findsWidgets);
    expect(find.text('保存记录'), findsNothing);

    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('记录'));
    await tester.pumpAndSettle();

    expect(find.text('我的记录'), findsOneWidget);
    expect(find.text('4 条资料 · 本地存储'), findsOneWidget);
    expect(find.text('刚刚'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            RegExp(r'^\d{2}:\d{2}$').hasMatch(widget.data ?? ''),
      ),
      findsWidgets,
    );
    expect(store.records, hasLength(4));
  });

  testWidgets('记录切回拍摄后保留区内结果底栏', (tester) async {
    _usePhone(tester);

    await tester.pumpWidget(
      pumpableApp(
        locale: const Locale('zh'),
        desktop: false,
        recognitionDelay: Duration.zero,
        pickPhoto: ({required bool camera}) async => 'sample',
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('证件'));
    await tester.pumpAndSettle();
    await tester.tap(_captureButton());
    await tester.pumpAndSettle();
    await tester.tap(find.text('开始识别'));
    await tester.pump();
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('查看详情'), findsOneWidget);

    await tester.tap(find.text('记录'));
    await tester.pumpAndSettle();
    expect(find.text('我的记录'), findsOneWidget);

    await tester.tap(find.text('拍摄'));
    await tester.pumpAndSettle();

    expect(find.text('查看详情'), findsOneWidget);
    expect(find.text('开始识别'), findsNothing);
    expect(find.text('相册'), findsNothing);
  });

  testWidgets('搜索能过滤记录，关闭脱敏会更新设置', (tester) async {
    _usePhone(tester);

    await tester.pumpWidget(
      pumpableApp(locale: const Locale('zh'), desktop: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('记录'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '车牌');
    await tester.pump();

    expect(find.text('京A·12345'), findsOneWidget);
    expect(find.text('会议室门牌'), findsNothing);

    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('默认脱敏显示'));
    await tester.pump();
    expect(readStoreEngine(tester).maskByDefault, isFalse);

    await tester.tap(find.text('应用锁'));
    await tester.pump();
    expect(readStoreEngine(tester).appLock, isTrue);
  });

  testWidgets('切换语言后，已有记录显示对应文案', (tester) async {
    _usePhone(tester);

    await tester.pumpWidget(pumpableApp(desktop: false));
    final container = testContainer(tester);
    container.read(recordStoreProvider.notifier).setLanguageCode('en');
    await tester.pumpAndSettle();

    expect(find.text('Album'), findsOneWidget);
    await tester.tap(find.text('Records'));
    await tester.pumpAndSettle();
    expect(find.text('My records'), findsOneWidget);
    expect(find.text('ID document·ID card'), findsOneWidget);
    expect(find.text('09:41'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('会议室门牌'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('简体中文'));
    await tester.pumpAndSettle();

    expect(readStoreEngine(tester).languageCode, 'zh');
    expect(find.text('设置'), findsWidgets);
    await tester.tap(find.text('记录'));
    await tester.pumpAndSettle();
    expect(find.text('证件·身份证'), findsOneWidget);
    expect(find.text('09:41'), findsOneWidget);
    expect(find.text('今天'), findsOneWidget);
    expect(find.text('会议室门牌'), findsOneWidget);
  });

  testWidgets('外观可以在浅色和深色之间切换', (tester) async {
    _usePhone(tester);

    await tester.pumpWidget(pumpableApp(locale: const Locale('zh'), desktop: false));
    testContainer(tester)
        .read(recordStoreProvider.notifier)
        .setAppearanceCode('light');
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.text('相册'))).scaffoldBackgroundColor,
      const Color(0xFFF4F7F6),
    );
    expect(_boxColor(const Color(0xFFFFFFFF)), findsWidgets);

    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('外观'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('深色'));
    await tester.pumpAndSettle();

    expect(readStoreEngine(tester).appearanceCode, 'dark');
    expect(
      Theme.of(tester.element(find.text('让资料只属于你'))).scaffoldBackgroundColor,
      const Color(0xFF0E1A18),
    );

    await tester.tap(find.text('拍摄'));
    await tester.pumpAndSettle();
    expect(_boxColor(const Color(0xFF132B28)), findsOneWidget);
  });

  testWidgets('桌面端只提供选择图片', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      pumpableApp(
        locale: const Locale('zh'),
        desktop: true,
        recognitionDelay: Duration.zero,
        pickPhoto: ({required bool camera}) async {
          expect(camera, isFalse);
          return 'sample';
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('拍照'), findsNothing);
    expect(find.text('相册'), findsNothing);
    expect(find.text('选择图片'), findsWidgets);
    await tester.tap(find.text('身份证'));
    await tester.pumpAndSettle();
    final choose = find.text('选择图片').last;
    await tester.ensureVisible(choose);
    await tester.tap(choose, warnIfMissed: false);
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('开始识别'), findsOneWidget);
    expect(find.text('重选图片'), findsOneWidget);
    expect(find.text('重拍'), findsNothing);
  });

  testWidgets('记录可以按时间或类型分组，组头可以折叠', (tester) async {
    _usePhone(tester);

    await tester.pumpWidget(
      pumpableApp(locale: const Locale('zh'), desktop: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('记录'));
    await tester.pumpAndSettle();

    expect(find.text('时间'), findsOneWidget);
    expect(find.text('今天'), findsOneWidget);
    expect(find.text('09:41'), findsOneWidget);
    expect(find.text('证件·身份证'), findsOneWidget);
    expect(find.text('默认脱敏显示'), findsNothing);

    await tester.tap(find.text('时间'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('类型'));
    await tester.pumpAndSettle();

    expect(find.text('证件'), findsOneWidget);
    expect(find.text('车牌'), findsOneWidget);
    expect(find.text('文件'), findsOneWidget);
    expect(find.text('证件·身份证'), findsOneWidget);

    await tester.tap(find.text('证件'));
    await tester.pumpAndSettle();
    expect(find.text('证件·身份证'), findsNothing);
    expect(find.text('车牌·蓝牌'), findsOneWidget);
  });

  testWidgets('证件照裁切后保存，不进入识别', (tester) async {
    _usePhone(tester);

    await tester.pumpWidget(
      pumpableApp(
        locale: const Locale('zh'),
        desktop: false,
        recognitionDelay: Duration.zero,
        pickPhoto: ({required bool camera}) async => 'sample',
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('证件照'));
    await tester.pumpAndSettle();
    await tester.tap(_captureButton());
    await tester.pumpAndSettle();

    expect(find.text('保存'), findsOneWidget);
    expect(find.text('开始识别'), findsNothing);
    final before = readStoreEngine(tester).records.length;
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(find.text('查看详情'), findsNothing);
    expect(find.text('相册'), findsOneWidget);
    final store = readStoreEngine(tester);
    expect(store.records, hasLength(before + 1));
    expect(store.records.first.group, FrameGroup.portrait);
    expect(store.records.first.fields, isEmpty);

    await tester.tap(find.text('记录'));
    await tester.pumpAndSettle();
    expect(find.text('证件照·一寸'), findsOneWidget);
    expect(find.text('未识别'), findsNothing);

    await tester.tap(find.text('证件照·一寸'));
    await tester.pumpAndSettle();
    expect(find.text('识别文字'), findsNothing);
    expect(find.text('未识别'), findsNothing);
    expect(find.text('复制'), findsNothing);
    expect(find.text('分享'), findsOneWidget);
    expect(find.text('删除记录'), findsOneWidget);
  });

  testWidgets('记录可以复制全部文字，长按可以删除', (tester) async {
    _usePhone(tester);

    await tester.pumpWidget(
      pumpableApp(locale: const Locale('zh'), desktop: false),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('记录'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('张三'));
    await tester.pumpAndSettle();
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.ensureVisible(find.text('复制'));
    await tester.tap(find.text('复制'));
    await tester.pumpAndSettle();
    expect(find.text('已复制全部文字'), findsOneWidget);
    expect(copied, contains('张三'));
    expect(copied, contains('1101••••••••1234'));
    expect(copied, isNot(contains('110101199001011234')));
    expect(copied, isNot(contains('姓名')));
    expect(copied, isNot(contains('公民身份号码')));

    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();

    await tester.longPress(find.text('张三'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '删除记录'));
    await tester.pumpAndSettle();

    expect(find.text('张三'), findsNothing);
    expect(
      readStoreEngine(tester).records.any((record) => record.id == 'id-zhang'),
      isFalse,
    );
  });
}

Finder _captureButton() {
  final shutter = find.byType(ShutterButton);
  if (shutter.evaluate().isNotEmpty) return shutter;
  return find.text('选择照片');
}

void _usePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Finder _boxColor(Color color) {
  return find.byWidgetPredicate((widget) {
    final decoration = widget is Container ? widget.decoration : null;
    return decoration is BoxDecoration && decoration.color == color;
  });
}