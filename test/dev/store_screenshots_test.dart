import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../provider_scope.dart';
import 'store_creative_boards.dart';
import 'store_screenshot_frame.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    if (!_shots) return;
    SharedPreferences.setMockInitialValues({});
    await initTestRepository();
    final noto = FontLoader('Noto Sans SC')
      ..addFont(rootBundle.load('assets/fonts/NotoSansSC-Variable.ttf'));
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter-Variable.ttf'));
    await Future.wait([noto.load(), inter.load()]);
  });

  testWidgets(
    '导出商店截图',
    (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/camera'),
        (call) async => call.method == 'availableCameras' ? <Object?>[] : null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/camera'),
          null,
        ),
      );

      const devices = [
        _Device('iphone-6.9', Size(1320, 2868), 3, StoreScreenshotPlatform.ios),
        _Device('iphone-6.5', Size(1284, 2778), 3, StoreScreenshotPlatform.ios),
        _Device('ipad-13', Size(2064, 2752), 2, StoreScreenshotPlatform.ios),
        _Device(
          'play-phone',
          Size(1080, 2400),
          3,
          StoreScreenshotPlatform.android,
        ),
      ];

      for (final device in devices) {
        final logical = device.physical / device.ratio;
        tester.view.physicalSize = logical;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          RepaintBoundary(
            key: const ValueKey('shot'),
            child: StoreScreenshotFrame(
              platform: device.platform,
              width: logical.width,
              height: logical.height,
              child: pumpableApp(
                key: ValueKey(device.folder),
                locale: const Locale('zh'),
                desktop: false,
              ),
            ),
          ),
        );
        await _settle(tester);
        final certificate = find.text('证件');
        if (certificate.evaluate().isNotEmpty) {
          await tester.tap(certificate.first);
          await _settle(tester);
        }
        await _write(tester, device, '01-capture.png');

        await tester.tap(find.text('记录'));
        await _settle(tester);
        await _write(tester, device, '02-library.png');

        await tester.tap(find.text('张三').first);
        await _settle(tester);
        await _write(tester, device, '03-detail.png');

        await tester.tap(find.byTooltip('返回'));
        await _settle(tester);
        await tester.tap(find.text('设置'));
        await _settle(tester);
        await tester.scrollUntilVisible(
          find.text('国家'),
          120,
          scrollable: find.byType(Scrollable).first,
        );
        await _settle(tester);
        await _write(tester, device, '04-settings.png');
      }

      final phoneShot = File(
        'docs/store-screenshots/iphone-6.9/01-capture.png',
      ).readAsBytesSync();

      tester.view.physicalSize = StoreSearchResultsCreative.size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        RepaintBoundary(
          key: const ValueKey('creative-search'),
          child: StoreSearchResultsCreative(phoneScreenshot: phoneShot),
        ),
      );
      await _settle(tester);
      await expectLater(
        find.byKey(const ValueKey('creative-search')),
        matchesGoldenFile(
          '../../docs/store-screenshots/creative/search-results-zh.png',
        ),
      );

      tester.view.physicalSize = StoreProductHeaderCreative.size;
      await tester.pumpWidget(
        RepaintBoundary(
          key: const ValueKey('creative-header'),
          child: StoreProductHeaderCreative(phoneScreenshot: phoneShot),
        ),
      );
      await _settle(tester);
      await expectLater(
        find.byKey(const ValueKey('creative-header')),
        matchesGoldenFile(
          '../../docs/store-screenshots/creative/product-page-header-zh.png',
        ),
      );
    },
    skip: !_shots,
    timeout: const Timeout(Duration(minutes: 8)),
  );
}

bool get _shots => Platform.environment['SNAPSHOT_SCREENSHOTS'] == '1';

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _write(WidgetTester tester, _Device device, String name) async {
  await expectLater(
    find.byKey(const ValueKey('shot')),
    matchesGoldenFile(
      '../../docs/store-screenshots/${device.folder}/$name',
    ),
  );
}

class _Device {
  const _Device(
    this.folder,
    this.physical,
    this.ratio,
    this.platform,
  );

  final String folder;
  final Size physical;
  final double ratio;
  final StoreScreenshotPlatform platform;
}