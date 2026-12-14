import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/capture/capture_country.dart';
import '../../domain/capture/capture_frames.dart';
import '../../domain/capture/crop_region.dart';
import '../../domain/record/record_models.dart';
import '../../domain/record/record_revision.dart';
import '../../domain/store/library_grouping.dart';
import '../../domain/store/record_store_state.dart';
import '../../platform/capture_capability.dart';
import '../../recognition/field_parser.dart';
import '../../recognition/ocr_box_mapper.dart';
import '../../recognition/ocr_document.dart';
import '../../recognition/oriented_photo.dart';
import '../../recognition/perspective_warp.dart';
import '../../recognition/recognizer.dart';
import '../persistence/record_repository.dart';
import '../persistence/storage_paths.dart';
import 'sample_records.dart';

/// Mutable capture and library engine; UI reads [RecordStoreState] via Riverpod.
class RecordStore {
  RecordStore({
    this.recognitionDelay = const Duration(milliseconds: 900),
    this.pickPhoto,
    this.recognizer = const MockRecognizer(),
    Locale? systemLocale,
    this.repository,
    this.onChanged,
    List<SnapshotRecord>? seed,
    bool withSampleData = false,
  }) : records = List<SnapshotRecord>.of(
         seed ?? (withSampleData ? sampleRecords : const []),
       ),
       this.systemLocale = systemLocale ?? PlatformDispatcher.instance.locale {
    _alignFrames();
  }

  final VoidCallback? onChanged;

  final Duration recognitionDelay;
  final PhotoPicker? pickPhoto;
  final Recognizer recognizer;
  final RecordRepository? repository;

  List<SnapshotRecord> records;
  String query = '';
  List<FrameGroup> groupOrder = List<FrameGroup>.of(captureGroups);
  String frameId = defaultFrameId[FrameGroup.file]!;
  final Map<FrameGroup, String> selectedByGroup = Map<FrameGroup, String>.of(
    defaultFrameId,
  );
  List<CustomRatio> customRatios = [];
  /// `null` follows the system language. Otherwise `zh` or `en`.
  String? languageCode;

  /// `null` follows [systemLocale]. Otherwise an ISO 3166-1 alpha-2 code.
  String? countryCode;
  Locale systemLocale;

  /// `null` follows the system appearance. Otherwise `light` or `dark`.
  String? appearanceCode;
  PendingPhoto? pendingPhoto;
  bool pendingPhotoLoading = false;
  SnapshotRecord? pendingResult;
  CropRegion? pendingCrop;

  /// Selection quad on the original photo, normalized, recorded when recognition starts.
  List<Offset>? imageQuad;
  Uint8List? regionBytes;
  Uint8List? rectangleBytes;

  /// How [pendingLines] boxes map onto [pendingPhoto] for the capture overlay.
  OcrImageSpace ocrImageSpace = OcrImageSpace.fullPhoto;
  Rect? ocrCropOnImage;
  String? _committedPendingId;
  bool maskByDefault = true;
  LibraryGrouping libraryGrouping = LibraryGrouping.time;
  bool localProcessing = true;
  bool appLock = false;

  Locale? get locale => languageCode == null ? null : Locale(languageCode!);

  ThemeMode get themeMode => switch (appearanceCode) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };


  bool _prefsLoaded = false;

  void _notify() => onChanged?.call();

  RecordStoreState toState() {
    return RecordStoreState(
      records: List<SnapshotRecord>.unmodifiable(records),
      query: query,
      groupOrder: List<FrameGroup>.unmodifiable(groupOrder),
      frameId: frameId,
      selectedByGroup: Map<FrameGroup, String>.unmodifiable(selectedByGroup),
      customRatios: List<CustomRatio>.unmodifiable(customRatios),
      languageCode: languageCode,
      countryCode: countryCode,
      systemLocale: systemLocale,
      appearanceCode: appearanceCode,
      pendingPhoto: pendingPhoto,
      pendingPhotoLoading: pendingPhotoLoading,
      pendingResult: pendingResult,
      pendingCrop: pendingCrop,
      imageQuad: imageQuad == null ? null : List<Offset>.unmodifiable(imageQuad!),
      regionBytes: regionBytes,
      rectangleBytes: rectangleBytes,
      ocrImageSpace: ocrImageSpace,
      ocrCropOnImage: ocrCropOnImage,
      maskByDefault: maskByDefault,
      libraryGrouping: libraryGrouping,
      localProcessing: localProcessing,
      appLock: appLock,
      prefsLoaded: _prefsLoaded,
      committedPendingId: _committedPendingId,
    );
  }

  void markPrefsPersistenceReady() {
    _prefsLoaded = true;
  }

  Future<void> loadFromDisk() async {
    final repo = repository;
    if (repo == null) return;
    final prefs = await repo.loadPrefs();
    maskByDefault = prefs.maskByDefault;
    libraryGrouping = prefs.libraryGrouping;
    localProcessing = prefs.localProcessing;
    appLock = prefs.appLock;
    languageCode = prefs.languageCode;
    countryCode = prefs.countryCode;
    appearanceCode = prefs.appearanceCode;
    frameId = prefs.frameId;
    groupOrder = List<FrameGroup>.of(prefs.groupOrder);
    if (prefs.selectedByGroup != null) {
      selectedByGroup
        ..clear()
        ..addAll(prefs.selectedByGroup!);
    }
    customRatios = List<CustomRatio>.of(prefs.customRatios);
    _alignFrames();
    records = await repo.loadAndReconcileRecords();
    markPrefsPersistenceReady();
    _notify();
  }

  void _persistPrefs() {
    final repo = repository;
    if (repo == null || !_prefsLoaded) return;
    unawaited(repo.savePrefs(this));
  }

  String? mediaPathFor(SnapshotRecord record, {required bool crop}) {
    final repo = repository;
    final rel = crop ? record.cropRelPath : record.originalRelPath;
    if (repo == null || rel == null) return null;
    return repo.files.absolutePath(rel);
  }

  SnapshotRecord? recordById(String id) {
    for (final record in records) {
      if (record.id == id) return record;
    }
    return pendingResult?.id == id ? pendingResult : null;
  }

  void setQuery(String value) {
    query = value;
    _notify();
  }

  CaptureFrame get currentFrame => _frameById(frameId);

  List<FrameGroup> get tabGroups => groupOrder.take(4).toList(growable: false);

  List<CaptureFrame> framesFor(FrameGroup group) {
    return framesIn(group, customRatios);
  }

  CaptureFrame _frameById(String id) {
    final builtin = builtinById(id);
    if (builtin != null) return builtin;
    for (final ratio in customRatios) {
      if (ratio.id == id) return ratio.toFrame();
    }
    return builtinById(defaultFrameId[FrameGroup.file]!)!;
  }

  void selectFrame(String id) {
    final frame = _frameById(id);
    final frameChanged = frameId != frame.id;
    frameId = frame.id;
    selectedByGroup[frame.group] = frame.id;
    pendingCrop = CropRegion.defaultForAspect(frame.aspect);
    if (frameChanged) {
      _reparsePendingFromEngine(frame.group);
    }
    _persistPrefs();
    _notify();
  }

  void setPendingCrop(CropRegion region) {
    pendingCrop = region;
    _notify();
  }

  void resetPendingCrop() {
    pendingCrop = CropRegion.defaultForAspect(currentFrame.aspect);
    _notify();
  }

  void _reparsePendingFromEngine(FrameGroup group) {
    final engine = pendingResult?.lastEngineRevision;
    if (engine?.ocrLines == null) return;
    final doc = OcrDocument(lines: engine!.ocrLines!);
    var record = FieldParser.parse(
      id: pendingResult!.id,
      document: doc,
      template: FrameTemplate.byId(frameId),
    );
    record = _mergeManualFields(record, pendingResult!);
    final revision = RecordRevision(
      source: RevisionSource.reframe,
      at: DateTime.now(),
      fields: record.activeFields,
      ocrLines: engine.ocrLines,
      cropCorners: engine.cropCorners,
    );
    final prev = pendingResult!;
    pendingResult = SnapshotRecord(
      id: prev.id,
      time: prev.time,
      fields: record.fields,
      warning: record.warning,
      revisions: [...prev.revisions, revision],
      savedAt: prev.savedAt,
      frameId: record.frameId ?? frameId,
      originalRelPath: prev.originalRelPath,
      cropRelPath: prev.cropRelPath,
      cropCornersJson: prev.cropCornersJson,
    );
  }

  SnapshotRecord _mergeManualFields(
    SnapshotRecord record,
    SnapshotRecord previous,
  ) {
    final keys = previous.manualTouchedKeys;
    if (keys.isEmpty) return record;
    final byKey = {for (final f in record.activeFields) f.key: f};
    final prior = {for (final f in previous.activeFields) f.key: f};
    final merged = <RecordField>[];
    for (final field in record.activeFields) {
      if (keys.contains(field.key) && prior.containsKey(field.key)) {
        merged.add(prior[field.key]!);
      } else {
        merged.add(byKey[field.key] ?? field);
      }
    }
    for (final key in keys) {
      if (!merged.any((f) => f.key == key) && prior.containsKey(key)) {
        merged.add(prior[key]!);
      }
    }
    return SnapshotRecord(
      id: record.id,
      time: record.time,
      fields: merged,
      warning: record.warning,
      revisions: record.revisions,
      savedAt: record.savedAt,
      frameId: record.frameId,
      originalRelPath: record.originalRelPath,
      cropRelPath: record.cropRelPath,
      cropCornersJson: record.cropCornersJson,
    );
  }

  void selectGroup(FrameGroup group) {
    final frames = framesIn(group, customRatios, country: captureCountry);
    final saved = selectedByGroup[group];
    final id = frames.any((frame) => frame.id == saved)
        ? saved!
        : defaultFrameFor(group, captureCountry);
    selectFrame(id);
  }

  String? get captureCountry => resolveCaptureCountry(
        preference: countryCode,
        systemLocale: systemLocale,
        appLanguageCode: languageCode,
      );

  void _alignFrames() {
    final country = captureCountry;
    for (final group in const [FrameGroup.certificate, FrameGroup.plate]) {
      final ids = framesIn(group, customRatios, country: country)
          .map((frame) => frame.id)
          .toSet();
      final saved = selectedByGroup[group];
      if (saved == null || !ids.contains(saved)) {
        selectedByGroup[group] = defaultFrameFor(group, country);
      }
    }
    final current = builtinById(frameId);
    if (current != null &&
        (current.group == FrameGroup.certificate ||
            current.group == FrameGroup.plate) &&
        !framesIn(current.group, customRatios, country: country)
            .any((frame) => frame.id == frameId)) {
      frameId = selectedByGroup[current.group]!;
      pendingCrop = CropRegion.defaultForAspect(currentFrame.aspect);
    }
  }

  void reorderGroups(int oldIndex, int newIndex) {
    final next = [...groupOrder];
    final group = next.removeAt(oldIndex);
    next.insert(newIndex, group);
    groupOrder = next;
    _persistPrefs();
    _notify();
  }

  void addCustomRatio({
    required String name,
    required double width,
    required double height,
  }) {
    final ratio = CustomRatio(
      id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      width: width,
      height: height,
    );
    customRatios = [...customRatios, ratio];
    _persistPrefs();
    selectFrame(ratio.id);
  }

  void setLanguageCode(String? code) {
    languageCode = code;
    _alignFrames();
    _persistPrefs();
    _notify();
  }

  void setCountryCode(String? code) {
    countryCode = code?.toUpperCase();
    _alignFrames();
    _persistPrefs();
    _notify();
  }

  void setSystemLocale(Locale locale) {
    if (systemLocale == locale) return;
    systemLocale = locale;
    _alignFrames();
    _notify();
  }

  void setAppearanceCode(String? code) {
    appearanceCode = code;
    _persistPrefs();
    _notify();
  }

  void setMaskByDefault(bool value) {
    maskByDefault = value;
    _persistPrefs();
    _notify();
  }

  void setLibraryGrouping(LibraryGrouping value) {
    libraryGrouping = value;
    _persistPrefs();
    _notify();
  }

  void setLocalProcessing(bool value) {
    localProcessing = value;
    _persistPrefs();
    _notify();
  }

  void setAppLock(bool value) {
    appLock = value;
    _persistPrefs();
    _notify();
  }

  void setRecognitionType(String id) {
    selectFrame(id);
  }

  Future<bool> takePhoto({required bool camera}) async {
    if (camera && !supportsCamera) return false;
    if (pickPhoto != null) {
      final path = await pickPhoto!(camera: camera);
      if (path == null) return false;
      pendingPhoto = path == 'sample'
          ? PendingPhoto.samplePhoto
          : const PendingPhoto();
      pendingCrop = CropRegion.defaultForAspect(currentFrame.aspect);
      pendingResult = null;
      imageQuad = null;
      regionBytes = null;
      rectangleBytes = null;
      ocrImageSpace = OcrImageSpace.fullPhoto;
      ocrCropOnImage = null;
      _notify();
      return true;
    }

    try {
      final file = await ImagePicker().pickImage(
        source: camera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 85,
      );
      if (file == null) return false;
      await _ingestPhotoBytes(await file.readAsBytes());
      _notify();
      return true;
    } catch (_) {
      pendingPhotoLoading = false;
      return false;
    }
  }

  Future<void> useCapturedPhoto(Uint8List bytes) async {
    await _ingestPhotoBytes(bytes);
    _notify();
  }

  Future<void> _ingestPhotoBytes(Uint8List raw) async {
    pendingPhotoLoading = true;
    _notify();
    try {
      pendingPhoto = await orientedPhoto(raw);
      pendingCrop = CropRegion.defaultForAspect(currentFrame.aspect);
      pendingResult = null;
      imageQuad = null;
      regionBytes = null;
      rectangleBytes = null;
      ocrImageSpace = OcrImageSpace.fullPhoto;
      ocrCropOnImage = null;
    } finally {
      pendingPhotoLoading = false;
    }
  }

  /// Clears recognition output but keeps the current photo and crop.
  void clearRecognitionResult() {
    pendingResult = null;
    imageQuad = null;
    regionBytes = null;
    rectangleBytes = null;
    ocrImageSpace = OcrImageSpace.fullPhoto;
    ocrCropOnImage = null;
    _committedPendingId = null;
    _notify();
  }

  void clearPending() {
    pendingPhotoLoading = false;
    pendingPhoto = null;
    pendingCrop = null;
    pendingResult = null;
    imageQuad = null;
    regionBytes = null;
    rectangleBytes = null;
    ocrImageSpace = OcrImageSpace.fullPhoto;
    ocrCropOnImage = null;
    _committedPendingId = null;
    _notify();
  }

  /// Writes [pendingResult] into [records] once per pending id. Keeps pending
  /// state so the capture preview and result page still work.
  void commitPendingRecord() {
    final result = pendingResult;
    if (result == null || _committedPendingId == result.id) return;
    records = [result, ...records];
    _committedPendingId = result.id;
    query = '';
    _notify();
  }

  List<OcrLine> get pendingLines {
    final revisions = pendingResult?.revisions ?? const <RecordRevision>[];
    for (final revision in revisions.reversed) {
      final lines = revision.detailedLines;
      if (lines != null) return lines;
    }
    return const [];
  }

  /// Crops [imageCorners] on the pending photo and stores the rectangle bytes.
  Future<void> _prepareCrop(List<Offset>? imageCorners) async {
    final photo = pendingPhoto?.bytes;
    imageQuad = imageCorners != null && imageCorners.length == 4
        ? imageCorners
        : null;
    regionBytes = null;
    rectangleBytes = null;
    if (photo != null && imageQuad != null) {
      regionBytes = PerspectiveWarp.cropBounds(
        sourceBytes: photo,
        cornersNormalized: imageQuad!,
      );
      final warped = await PerspectiveWarp.warp(
        sourceBytes: photo,
        cornersNormalized: imageQuad!,
      );
      rectangleBytes = warped?.bytes;
    }
    if (imageQuad == null) {
      ocrImageSpace = OcrImageSpace.fullPhoto;
      ocrCropOnImage = null;
    } else if (rectangleBytes != null) {
      ocrImageSpace = OcrImageSpace.warpedQuad;
      ocrCropOnImage = null;
    } else {
      ocrImageSpace = OcrImageSpace.axisAlignedCrop;
      ocrCropOnImage = OcrBoxMapper.axisCropOnImage(imageQuad!);
    }
  }

  /// [imageCorners] are normalized on the original photo. The quad is cropped,
  /// warped to a rectangle, and only that rectangle is recognized.
  Future<void> finishRecognition({List<Offset>? imageCorners}) async {
    final prev = pendingResult;
    final id = prev?.id ?? 'new-${DateTime.now().microsecondsSinceEpoch}';
    await _prepareCrop(imageCorners);
    final photo = pendingPhoto?.bytes;
    final ocrBytes = rectangleBytes ?? (imageQuad == null ? photo : regionBytes);
    pendingResult = await recognizer.recognize(
      id: id,
      template: currentFrame.template,
      bytes: ocrBytes,
      cropCornersNormalized: imageQuad,
      manualTouchedKeys: prev?.manualTouchedKeys ?? const {},
      previousActiveFields: prev?.activeFields,
    );
    _notify();
  }

  /// Portrait and custom frames keep the crop and skip recognition.
  Future<void> saveCroppedPhoto({List<Offset>? imageCorners}) async {
    if (currentFrame.group.supportsOcr) return;
    await _prepareCrop(imageCorners);
    pendingResult = SnapshotRecord(
      id: 'crop-${DateTime.now().microsecondsSinceEpoch}',
      time: RecordTime.justNow,
      fields: const [],
      frameId: frameId,
    );
    _notify();
    await savePending();
  }

  void appendManualRevision(
    Set<FieldKey> touchedKeys,
    List<RecordField> fields,
  ) {
    final pending = pendingResult;
    if (pending == null) return;
    pendingResult = _withManualRevision(pending, touchedKeys, fields);
    _notify();
  }

  /// User edit for a saved or pending record. OCR engine revisions stay intact.
  Future<void> updateRecordField({
    required String recordId,
    required FieldKey key,
    required String plain,
  }) async {
    final index = records.indexWhere((r) => r.id == recordId);
    SnapshotRecord? record = index >= 0 ? records[index] : null;
    if (pendingResult?.id == recordId) {
      record = pendingResult;
    }
    if (record == null) return;

    final next = _applyFieldEdit(record, key, plain);
    if (index >= 0) {
      records = [
        for (var i = 0; i < records.length; i++)
          if (i == index) next else records[i],
      ];
    }
    if (pendingResult?.id == recordId) {
      pendingResult = next;
    }
    if (next.savedAt != null) {
      await repository?.persistRecordMetadata(next);
    }
    _notify();
  }

  static SnapshotRecord _withManualRevision(
    SnapshotRecord record,
    Set<FieldKey> touchedKeys,
    List<RecordField> fields,
  ) {
    final revision = RecordRevision(
      source: RevisionSource.manual,
      at: DateTime.now(),
      fields: fields,
      touchedKeys: touchedKeys,
    );
    return record.withRevision(revision);
  }

  SnapshotRecord _applyFieldEdit(
    SnapshotRecord record,
    FieldKey key,
    String plain,
  ) {
    final merged = _replaceFieldPlain(record.activeFields, key, plain);
    return _withManualRevision(record, {key}, merged);
  }

  static List<RecordField> _replaceFieldPlain(
    List<RecordField> active,
    FieldKey key,
    String plain,
  ) {
    var found = false;
    final out = <RecordField>[];
    for (final field in active) {
      if (field.key == key) {
        found = true;
        out.add(
          RecordField(
            key: key,
            plain: plain,
            masked: field.masked,
            maskBadge: field.maskBadge,
            value: null,
          ),
        );
      } else {
        out.add(field);
      }
    }
    if (!found) {
      out.add(RecordField(key: key, plain: plain));
    }
    return out;
  }

  Future<void> savePending({bool retainCapturePreview = false}) async {
    final result = pendingResult;
    if (result == null) return;

    if (records.any((r) => r.id == result.id && r.savedAt != null)) {
      if (!retainCapturePreview) _discardPendingCapture();
      _notify();
      return;
    }

    final photo = pendingPhoto?.bytes;
    final cropBytes = rectangleBytes ?? regionBytes ?? photo;
    final repo = repository;

    if (repo != null && photo != null && cropBytes != null) {
      final savedAt = DateTime.now().toUtc();
      final cornersJson = imageQuad == null
          ? null
          : jsonEncode(
              imageQuad!.map((c) => {'dx': c.dx, 'dy': c.dy}).toList(),
            );
      final persisted = SnapshotRecord(
        id: result.id,
        time: RecordTime.justNow,
        fields: result.fields,
        warning: result.warning,
        revisions: result.revisions,
        savedAt: savedAt,
        frameId: frameId,
        originalRelPath: originalRelPath(result.id),
        cropRelPath: cropRelPath(result.id),
        cropCornersJson: cornersJson,
      );
      try {
        await repo.persistSavedRecord(
          record: persisted,
          originalBytes: photo,
          cropBytes: cropBytes,
        );
        records = [persisted, ...records];
        _committedPendingId = result.id;
      } catch (_) {
        rethrow;
      }
    } else {
      commitPendingRecord();
    }

    if (retainCapturePreview) {
      query = '';
      _notify();
      return;
    }
    _discardPendingCapture();
    query = '';
    _notify();
  }

  void _discardPendingCapture() {
    pendingResult = null;
    pendingPhoto = null;
    pendingCrop = null;
    imageQuad = null;
    regionBytes = null;
    rectangleBytes = null;
    _committedPendingId = null;
  }

  Future<void> deleteRecord(String id) async {
    await repository?.deleteRecord(id);
    records = records.where((r) => r.id != id).toList(growable: false);
    _notify();
  }

  Future<void> clearAllCaptureData() async {
    await repository?.clearAllCaptureData();
    records = [];
    clearPending();
    _notify();
  }
}
