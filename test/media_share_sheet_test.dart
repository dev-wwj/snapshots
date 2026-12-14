import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snapshots/data/share_targets.dart';
import 'package:snapshots/l10n/app_localizations.dart';
import 'package:snapshots/presentation/shared/media/media_share_sheet.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('分享抽屉铺满宽度，并列出具体应用', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    String? opened;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      shareChannel,
      (call) async {
        if (call.method == 'list') {
          return [
            {'id': 'com.apple.Notes', 'title': '备忘录'},
            {'id': 'com.apple.share.Messages.compose', 'title': '信息'},
            {'id': 'com.apple.share.Mail.compose', 'title': '邮件'},
          ];
        }
        if (call.method == 'share') {
          opened = (call.arguments as Map)['id'] as String?;
          return true;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        shareChannel,
        null,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAppTheme(AppPalette.light),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => MediaShareSheet.show(context, text: '张三'),
              child: const Text('打开'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(BottomSheet)).width, 1200);
    expect(find.text('其他应用'), findsNothing);
    expect(find.text('邮件'), findsOneWidget);
    expect(find.text('信息'), findsOneWidget);
    expect(find.text('备忘录'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('邮件')).dx,
      lessThan(tester.getTopLeft(find.text('信息')).dx),
    );
    expect(
      tester.getTopLeft(find.text('信息')).dx,
      lessThan(tester.getTopLeft(find.text('备忘录')).dx),
    );

    await tester.tap(find.text('邮件'));
    await tester.pumpAndSettle();
    expect(opened, 'com.apple.share.Mail.compose');
    expect(find.text('无法打开这个应用'), findsNothing);
  });
}