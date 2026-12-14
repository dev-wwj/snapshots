import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:snapshots/domain/capture/crop_region.dart';
import 'package:snapshots/domain/capture/capture_frames.dart';
import 'package:snapshots/data/store/record_store.dart' as store;
import 'package:snapshots/domain/record/record_models.dart';
import 'package:snapshots/domain/store/library_grouping.dart';
import 'package:snapshots/domain/store/record_store_state.dart';
import 'app_services_provider.dart';
import 'record_repository_provider.dart';

part 'record_store_provider.g.dart';

final systemLocaleProvider = Provider<Locale>(
  (ref) => PlatformDispatcher.instance.locale,
);

@Riverpod(keepAlive: true)
class RecordStore extends _$RecordStore {
  late store.RecordStore _engine;

  store.RecordStore get engine => _engine;

  void _sync() => state = _engine.toState();

  @override
  RecordStoreState build() {
    _engine = store.RecordStore(
      recognitionDelay: ref.watch(recognitionDelayProvider),
      pickPhoto: ref.watch(photoPickerProvider),
      recognizer: ref.watch(recognizerProvider),
      repository: ref.watch(recordRepositoryProvider),
      withSampleData: ref.watch(recordStoreUseSampleDataProvider),
      systemLocale: ref.watch(systemLocaleProvider),
      onChanged: _sync,
    );
    return _engine.toState();
  }

  Future<void> loadFromDisk() => _engine.loadFromDisk().then((_) => _sync());

  void markPrefsPersistenceReady() {
    _engine.markPrefsPersistenceReady();
    _sync();
  }

  String? mediaPathFor(SnapshotRecord record, {required bool crop}) =>
      _engine.mediaPathFor(record, crop: crop);

  SnapshotRecord? recordById(String id) => _engine.recordById(id);

  void setQuery(String value) => _engine.setQuery(value);

  void selectFrame(String id) => _engine.selectFrame(id);

  void setPendingCrop(CropRegion region) => _engine.setPendingCrop(region);

  void resetPendingCrop() => _engine.resetPendingCrop();

  void selectGroup(FrameGroup group) => _engine.selectGroup(group);

  void reorderGroups(int oldIndex, int newIndex) =>
      _engine.reorderGroups(oldIndex, newIndex);

  void addCustomRatio({
    required String name,
    required double width,
    required double height,
  }) =>
      _engine.addCustomRatio(name: name, width: width, height: height);

  void setLanguageCode(String? code) => _engine.setLanguageCode(code);

  void setCountryCode(String? code) => _engine.setCountryCode(code);

  void setSystemLocale(Locale locale) {
    _engine.setSystemLocale(locale);
    _sync();
  }

  void setAppearanceCode(String? code) => _engine.setAppearanceCode(code);

  void setMaskByDefault(bool value) => _engine.setMaskByDefault(value);

  void setLibraryGrouping(LibraryGrouping value) =>
      _engine.setLibraryGrouping(value);

  void setLocalProcessing(bool value) => _engine.setLocalProcessing(value);

  void setAppLock(bool value) => _engine.setAppLock(value);

  void setRecognitionType(String id) => _engine.setRecognitionType(id);

  Future<bool> takePhoto({required bool camera}) =>
      _engine.takePhoto(camera: camera);

  Future<void> useCapturedPhoto(Uint8List bytes) =>
      _engine.useCapturedPhoto(bytes);

  void clearRecognitionResult() => _engine.clearRecognitionResult();

  void clearPending() => _engine.clearPending();

  void commitPendingRecord() => _engine.commitPendingRecord();

  Future<void> finishRecognition({List<Offset>? imageCorners}) =>
      _engine.finishRecognition(imageCorners: imageCorners);

  Future<void> saveCroppedPhoto({List<Offset>? imageCorners}) =>
      _engine.saveCroppedPhoto(imageCorners: imageCorners);

  void appendManualRevision(
    Set<FieldKey> touchedKeys,
    List<RecordField> fields,
  ) =>
      _engine.appendManualRevision(touchedKeys, fields);

  Future<void> updateRecordField({
    required String recordId,
    required FieldKey key,
    required String plain,
  }) =>
      _engine.updateRecordField(recordId: recordId, key: key, plain: plain);

  Future<void> savePending({bool retainCapturePreview = false}) =>
      _engine.savePending(retainCapturePreview: retainCapturePreview);

  Future<void> deleteRecord(String id) => _engine.deleteRecord(id);

  Future<void> clearAllCaptureData() => _engine.clearAllCaptureData();
}