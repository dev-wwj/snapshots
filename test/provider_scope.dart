import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:snapshots/app/app.dart';
import 'package:snapshots/application/providers/app_services_provider.dart';
import 'package:snapshots/application/providers/record_repository_provider.dart';
import 'package:snapshots/application/providers/record_store_provider.dart';
import 'package:snapshots/data/persistence/record_repository.dart';
import 'package:snapshots/data/store/record_store.dart' as store;
import 'package:snapshots/domain/record/record_models.dart';
import 'package:snapshots/recognition/recognizer.dart';

late RecordRepository _testRepository;

Future<void> initTestRepository() async {
  final dir = Directory.systemTemp.createTempSync('snapshots_test_');
  _testRepository = await RecordRepository.openAtRoot(dir.path);
}

Widget pumpableApp({
  Key? key,
  Locale? locale,
  Locale systemLocale = const Locale('zh', 'CN'),
  bool? desktop,
  bool withSampleData = true,
  Duration recognitionDelay = const Duration(milliseconds: 900),
  PhotoPicker? pickPhoto,
}) {
  return ProviderScope(
    key: key,
    overrides: [
      systemLocaleProvider.overrideWithValue(systemLocale),
      recordRepositoryProvider.overrideWithValue(_testRepository),
      recognizerProvider.overrideWithValue(const MockRecognizer()),
      recordStoreUseSampleDataProvider.overrideWithValue(withSampleData),
      recognitionDelayProvider.overrideWithValue(recognitionDelay),
      if (pickPhoto != null) photoPickerProvider.overrideWithValue(pickPhoto),
      if (desktop != null) appDesktopProvider.overrideWithValue(desktop),
    ],
    child: SnapshotsApp(locale: locale, desktop: desktop),
  );
}

store.RecordStore readStoreEngine(WidgetTester tester) {
  final element = tester.element(find.byType(SnapshotsApp));
  final container = ProviderScope.containerOf(element);
  return container.read(recordStoreProvider.notifier).engine;
}

ProviderContainer testContainer(WidgetTester tester) {
  final element = tester.element(find.byType(SnapshotsApp));
  return ProviderScope.containerOf(element);
}