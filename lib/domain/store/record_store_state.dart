import 'dart:typed_data';
import 'dart:ui';

import '../capture/capture_country.dart';
import '../capture/capture_frames.dart';
import 'library_grouping.dart';
import '../capture/ocr_image_space.dart';
import '../capture/crop_region.dart';
import '../record/pending_photo.dart';
import '../record/record_models.dart';

/// Immutable snapshot of [`RecordStore`] for Riverpod UI.
class RecordStoreState {
  const RecordStoreState({
    required this.records,
    required this.query,
    required this.groupOrder,
    required this.frameId,
    required this.selectedByGroup,
    required this.customRatios,
    required this.languageCode,
    required this.countryCode,
    required this.systemLocale,
    required this.appearanceCode,
    required this.pendingPhoto,
    required this.pendingPhotoLoading,
    required this.pendingResult,
    required this.pendingCrop,
    required this.imageQuad,
    required this.regionBytes,
    required this.rectangleBytes,
    required this.ocrImageSpace,
    required this.ocrCropOnImage,
    required this.maskByDefault,
    required this.libraryGrouping,
    required this.localProcessing,
    required this.appLock,
    required this.prefsLoaded,
    required this.committedPendingId,
  });

  final List<SnapshotRecord> records;
  final String query;
  final List<FrameGroup> groupOrder;
  final String frameId;
  final Map<FrameGroup, String> selectedByGroup;
  final List<CustomRatio> customRatios;
  final String? languageCode;
  final String? countryCode;
  final Locale systemLocale;
  final String? appearanceCode;
  final PendingPhoto? pendingPhoto;
  final bool pendingPhotoLoading;
  final SnapshotRecord? pendingResult;
  final CropRegion? pendingCrop;
  final List<Offset>? imageQuad;
  final Uint8List? regionBytes;
  final Uint8List? rectangleBytes;
  final OcrImageSpace ocrImageSpace;
  final Rect? ocrCropOnImage;
  final bool maskByDefault;
  final LibraryGrouping libraryGrouping;
  final bool localProcessing;
  final bool appLock;
  final bool prefsLoaded;
  final String? committedPendingId;

  CaptureFrame get currentFrame => _frameById(frameId);

  List<FrameGroup> get tabGroups => groupOrder.take(4).toList(growable: false);

  String? get captureCountry => resolveCaptureCountry(
        preference: countryCode,
        systemLocale: systemLocale,
        appLanguageCode: languageCode,
      );

  List<CaptureFrame> framesFor(FrameGroup group) =>
      framesIn(group, customRatios, country: captureCountry);

  CaptureFrame _frameById(String id) {
    final builtin = builtinById(id);
    if (builtin != null) return builtin;
    for (final ratio in customRatios) {
      if (ratio.id == id) return ratio.toFrame();
    }
    return builtinById(defaultFrameId[FrameGroup.file]!)!;
  }

  SnapshotRecord? recordById(String id) {
    for (final record in records) {
      if (record.id == id) return record;
    }
    return pendingResult?.id == id ? pendingResult : null;
  }

  RecordStoreState copyWith({
    List<SnapshotRecord>? records,
    String? query,
    List<FrameGroup>? groupOrder,
    String? frameId,
    Map<FrameGroup, String>? selectedByGroup,
    List<CustomRatio>? customRatios,
    String? languageCode,
    bool clearLanguageCode = false,
    String? countryCode,
    bool clearCountryCode = false,
    Locale? systemLocale,
    String? appearanceCode,
    bool clearAppearanceCode = false,
    PendingPhoto? pendingPhoto,
    bool clearPendingPhoto = false,
    bool? pendingPhotoLoading,
    SnapshotRecord? pendingResult,
    bool clearPendingResult = false,
    CropRegion? pendingCrop,
    bool clearPendingCrop = false,
    List<Offset>? imageQuad,
    bool clearImageQuad = false,
    Uint8List? regionBytes,
    bool clearRegionBytes = false,
    Uint8List? rectangleBytes,
    bool clearRectangleBytes = false,
    OcrImageSpace? ocrImageSpace,
    Rect? ocrCropOnImage,
    bool clearOcrCropOnImage = false,
    bool? maskByDefault,
    LibraryGrouping? libraryGrouping,
    bool? localProcessing,
    bool? appLock,
    bool? prefsLoaded,
    String? committedPendingId,
    bool clearCommittedPendingId = false,
  }) {
    return RecordStoreState(
      records: records ?? this.records,
      query: query ?? this.query,
      groupOrder: groupOrder ?? this.groupOrder,
      frameId: frameId ?? this.frameId,
      selectedByGroup: selectedByGroup ?? this.selectedByGroup,
      customRatios: customRatios ?? this.customRatios,
      languageCode: clearLanguageCode ? null : (languageCode ?? this.languageCode),
      countryCode: clearCountryCode ? null : (countryCode ?? this.countryCode),
      systemLocale: systemLocale ?? this.systemLocale,
      appearanceCode:
          clearAppearanceCode ? null : (appearanceCode ?? this.appearanceCode),
      pendingPhoto: clearPendingPhoto ? null : (pendingPhoto ?? this.pendingPhoto),
      pendingPhotoLoading: pendingPhotoLoading ?? this.pendingPhotoLoading,
      pendingResult:
          clearPendingResult ? null : (pendingResult ?? this.pendingResult),
      pendingCrop: clearPendingCrop ? null : (pendingCrop ?? this.pendingCrop),
      imageQuad: clearImageQuad ? null : (imageQuad ?? this.imageQuad),
      regionBytes: clearRegionBytes ? null : (regionBytes ?? this.regionBytes),
      rectangleBytes:
          clearRectangleBytes ? null : (rectangleBytes ?? this.rectangleBytes),
      ocrImageSpace: ocrImageSpace ?? this.ocrImageSpace,
      ocrCropOnImage:
          clearOcrCropOnImage ? null : (ocrCropOnImage ?? this.ocrCropOnImage),
      maskByDefault: maskByDefault ?? this.maskByDefault,
      libraryGrouping: libraryGrouping ?? this.libraryGrouping,
      localProcessing: localProcessing ?? this.localProcessing,
      appLock: appLock ?? this.appLock,
      prefsLoaded: prefsLoaded ?? this.prefsLoaded,
      committedPendingId: clearCommittedPendingId
          ? null
          : (committedPendingId ?? this.committedPendingId),
    );
  }
}