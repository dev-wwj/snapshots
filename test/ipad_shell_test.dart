import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snapshots/domain/capture/crop_region.dart';
import 'package:snapshots/platform/capture_capability.dart';
import 'package:snapshots/presentation/features/capture/convex_quad_frame.dart';
import 'package:snapshots/presentation/shell/app_form_factor.dart';
import 'package:snapshots/presentation/shell/app_shell.dart';
import 'package:snapshots/presentation/features/capture/shutter_button.dart';
import 'package:snapshots/presentation/shell/desktop_side_nav.dart';
import 'package:snapshots/presentation/shell/ipad_rail.dart';
import 'package:snapshots/presentation/shell/navi_bar.dart';
import 'package:snapshots/presentation/shell/tablet_scope.dart';
import 'package:snapshots/theme/app_theme.dart';
import 'package:snapshots/theme/app_colors.dart';

import 'provider_scope.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await initTestRepository();
  });

  test('系统平台对应桌面或手持', () {
    for (final platform in const [
      TargetPlatform.linux,
      TargetPlatform.macOS,
      TargetPlatform.windows,
    ]) {
      expect(isDesktopPlatform(platform), isTrue, reason: platform.name);
    }
    for (final platform in const [
      TargetPlatform.android,
      TargetPlatform.fuchsia,
      TargetPlatform.iOS,
    ]) {
      expect(isDesktopPlatform(platform), isFalse, reason: platform.name);
    }
  });

  test('窗口尺寸解析成一个形态', () {
    expect(
      resolveAppFormFactor(desktop: true, size: const Size(390, 844)),
      AppFormFactor.desktop,
    );
    expect(
      resolveAppFormFactor(desktop: false, size: const Size(834, 1194)),
      AppFormFactor.tablet,
    );
    expect(
      resolveAppFormFactor(desktop: false, size: const Size(1194, 834)),
      AppFormFactor.tablet,
    );
    expect(
      resolveAppFormFactor(
        desktop: false,
        size: const Size(ShellLayout.tabletShortestSide, 900),
      ),
      AppFormFactor.tablet,
    );
    expect(
      resolveAppFormFactor(desktop: false, size: const Size(599, 900)),
      AppFormFactor.phone,
    );
    expect(
      resolveAppFormFactor(desktop: false, size: const Size(390, 844)),
      AppFormFactor.phone,
    );
    expect(
      resolveAppFormFactor(desktop: false, size: const Size(800, 500)),
      AppFormFactor.phone,
    );
  });

  testWidgets('手机仍是底部导航', (tester) async {
    _size(tester, const Size(390, 844));
    await tester.pumpWidget(
      pumpableApp(locale: const Locale('zh'), desktop: false),
    );
    await tester.pumpAndSettle();

    expect(_factor(tester), AppFormFactor.phone);
    expect(find.byType(NaviBar), findsOneWidget);
    expect(find.byType(IpadRail), findsNothing);
    expect(find.byType(DesktopSideNav), findsNothing);
  });

  testWidgets('偏宽但仍是手机的窗口保持底栏和 390 列', (tester) async {
    _size(tester, const Size(800, 500));
    await tester.pumpWidget(
      pumpableApp(locale: const Locale('zh'), desktop: false),
    );
    await tester.pumpAndSettle();

    expect(_factor(tester), AppFormFactor.phone);
    expect(find.byType(NaviBar), findsOneWidget);
    expect(find.byType(IpadRail), findsNothing);
    expect(
      tester.getSize(find.byType(NaviBar)).width,
      ShellLayout.phoneColumn - 48,
    );
  });

  testWidgets('iPad 使用左侧导航轨', (tester) async {
    _size(tester, const Size(834, 1194));
    await tester.pumpWidget(
      pumpableApp(locale: const Locale('zh'), desktop: false),
    );
    await tester.pumpAndSettle();

    expect(_factor(tester), AppFormFactor.tablet);
    expect(find.byType(IpadRail), findsOneWidget);
    expect(tester.getSize(find.byType(IpadRail)).width, ShellLayout.railWidth);
    expect(find.byType(NaviBar), findsNothing);
    expect(find.byType(DesktopSideNav), findsNothing);

    final shutter = tester.getRect(find.byType(ShutterButton));
    expect(shutter.bottom, greaterThan(1000));

    await tester.tap(find.text('记录'));
    await tester.pumpAndSettle();
    expect(find.text('我的记录'), findsOneWidget);

    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    expect(find.text('设置'), findsWidgets);
    expect(find.text('拍摄'), findsOneWidget);
  });

  testWidgets('桌面仍是侧栏而不是 iPad 轨', (tester) async {
    _size(tester, const Size(1280, 800));
    await tester.pumpWidget(
      pumpableApp(locale: const Locale('zh'), desktop: true),
    );
    await tester.pumpAndSettle();

    expect(_factor(tester), AppFormFactor.desktop);
    expect(find.byType(DesktopSideNav), findsOneWidget);
    expect(find.byType(IpadRail), findsNothing);
    expect(find.byType(NaviBar), findsNothing);
  });

  testWidgets('按尺寸会是手机的窗口在桌面仍是侧栏', (tester) async {
    // 800×500 would be phone (shortest side 500). Desktop capture needs
    // more than a 390 column beside the 220 side nav, so this uses a
    // width the existing desktop page can lay out.
    _size(tester, const Size(800, 500));
    await tester.pumpWidget(
      pumpableApp(locale: const Locale('zh'), desktop: true),
    );
    await tester.pumpAndSettle();

    expect(_factor(tester), AppFormFactor.desktop);
    expect(find.byType(DesktopSideNav), findsOneWidget);
    expect(find.byType(IpadRail), findsNothing);
    expect(find.byType(NaviBar), findsNothing);
  });

  testWidgets('取景框手柄中心贴在四角上', (tester) async {
    _size(tester, const Size(900, 1200));
    const size = Size(480, 640);
    final crop = CropRegion.defaultForAspect(
      3 / 4,
      viewAspect: size.width / size.height,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(AppPalette.light),
        home: Center(
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: ConvexQuadFrame(crop: crop, dimOutside: false),
          ),
        ),
      ),
    );

    final corners = crop.toPixel(size);
    final handles = tester
        .widgetList<Positioned>(find.byType(Positioned))
        .toList();
    expect(handles, hasLength(4));
    for (var i = 0; i < 4; i++) {
      final handle = handles[i];
      final center = Offset((handle.left ?? 0) + 7, (handle.top ?? 0) + 7);
      expect((center - corners[i]).distance, lessThan(0.5));
    }
  });
}

AppFormFactor _factor(WidgetTester tester) {
  return AppFormFactorScope.of(tester.element(find.byType(AppShell)));
}

void _size(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
