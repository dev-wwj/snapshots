import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snapshots/presentation/features/capture/shutter_button.dart';
import 'package:snapshots/presentation/shell/app_form_factor.dart';
import 'package:snapshots/presentation/shell/app_shell.dart';
import 'package:snapshots/presentation/shell/desktop_side_nav.dart';
import 'package:snapshots/presentation/shell/duo_hinge.dart';
import 'package:snapshots/presentation/shell/duo_top_nav.dart';
import 'package:snapshots/presentation/shell/ipad_rail.dart';
import 'package:snapshots/presentation/shell/navi_bar.dart';
import 'package:snapshots/presentation/shell/tablet_scope.dart';

import 'provider_scope.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await initTestRepository();
  });

  test('Duo 尺寸不会落到手机或 iPad', () {
    expect(
      resolveAppFormFactor(
        desktop: false,
        size: const Size(ShellLayout.duoOuterWidth, ShellLayout.duoOuterHeight),
      ),
      AppFormFactor.duoOuter,
    );
    expect(
      resolveAppFormFactor(
        desktop: false,
        size: const Size(ShellLayout.duoInnerWidth, ShellLayout.duoInnerHeight),
      ),
      AppFormFactor.duoInner,
    );
    expect(
      resolveAppFormFactor(desktop: false, size: const Size(834, 1194)),
      AppFormFactor.tablet,
    );
    expect(
      resolveAppFormFactor(desktop: false, size: const Size(390, 844)),
      AppFormFactor.phone,
    );
    expect(
      resolveAppFormFactor(desktop: true, size: const Size(890, 626)),
      AppFormFactor.desktop,
    );
  });

  testWidgets('外屏仍是底栏，快门在取景框下面', (tester) async {
    _size(
      tester,
      const Size(ShellLayout.duoOuterWidth, ShellLayout.duoOuterHeight),
    );
    await tester.pumpWidget(
      pumpableApp(locale: const Locale('zh'), desktop: false),
    );
    await tester.pumpAndSettle();

    expect(
      AppFormFactorScope.of(tester.element(find.byType(AppShell))),
      AppFormFactor.duoOuter,
    );
    expect(find.byType(NaviBar), findsOneWidget);
    expect(find.byType(IpadRail), findsNothing);
    expect(find.byType(DuoHinge), findsNothing);

    final shutter = tester.getRect(find.byType(ShutterButton));
    final nav = tester.getRect(find.byType(NaviBar));
    expect(shutter.bottom, lessThan(nav.top));
    expect(shutter.top, greaterThan(ShellLayout.duoOuterViewfinderHeight));
  });

  testWidgets('内屏按折痕分栏，快门在右窗格底部', (tester) async {
    _size(
      tester,
      const Size(ShellLayout.duoInnerWidth, ShellLayout.duoInnerHeight),
    );
    await tester.pumpWidget(
      pumpableApp(locale: const Locale('zh'), desktop: false),
    );
    await tester.pumpAndSettle();

    expect(
      AppFormFactorScope.of(tester.element(find.byType(AppShell))),
      AppFormFactor.duoInner,
    );
    expect(find.byType(DuoHinge), findsOneWidget);
    expect(find.byType(DuoTopNav), findsOneWidget);
    expect(find.byType(NaviBar), findsNothing);
    expect(find.byType(IpadRail), findsNothing);
    expect(find.byType(DesktopSideNav), findsNothing);

    final shutter = tester.getRect(find.byType(ShutterButton));
    expect(shutter.center.dx, greaterThan(ShellLayout.duoInnerWidth / 2));
    expect(shutter.bottom, greaterThan(ShellLayout.duoInnerHeight * 0.75));

    await tester.tap(find.text('记录'));
    await tester.pumpAndSettle();
    expect(find.text('我的记录'), findsOneWidget);
    expect(find.byType(DuoHinge), findsOneWidget);

    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    expect(find.text('外观'), findsOneWidget);
    expect(find.byType(DuoHinge), findsOneWidget);
  });
}

void _size(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
