import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:snapshots/domain/capture/capture_stage.dart';
import 'package:snapshots/domain/capture/crop_region.dart';
import 'package:snapshots/domain/store/record_store_state.dart';
import 'package:snapshots/l10n/l10n_lookup.dart';
import 'package:snapshots/platform/capture_capability.dart';
import 'package:snapshots/application/record_store_state_ui.dart';
import 'package:snapshots/application/providers/capture_controller_provider.dart';
import 'package:snapshots/application/providers/preview_transform_provider.dart';
import 'package:snapshots/application/providers/record_store_provider.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/theme/app_text.dart';
import 'package:snapshots/presentation/features/capture/capture_action.dart';
import 'package:snapshots/presentation/features/capture/capture_slot.dart';
import 'package:snapshots/presentation/features/capture/capture_stage_view.dart';
import 'package:snapshots/presentation/features/capture/capture_status_bar.dart';

import 'frame_tabs.dart';
import 'shutter_button.dart';

import 'package:snapshots/presentation/shared/design_system/privacy_notice.dart';
import 'package:snapshots/presentation/shared/design_system/ssp_button.dart';
import 'package:snapshots/presentation/shell/app_shell.dart';
import 'package:snapshots/presentation/shell/app_form_factor.dart';
import 'package:snapshots/presentation/shell/duo_hinge.dart';
import 'package:snapshots/presentation/shell/duo_top_nav.dart';
import 'package:snapshots/presentation/shell/tablet_scope.dart';

/// Viewfinder, region adjust, and recognition on one preview.
class CaptureSession extends ConsumerStatefulWidget {
  const CaptureSession({
    super.key,
    this.allowCamera = true,
    this.showTemplates = true,
  });

  final bool allowCamera;
  final bool showTemplates;

  @override
  ConsumerState<CaptureSession> createState() => _CaptureSessionState();
}

class _CaptureSessionState extends ConsumerState<CaptureSession> {
  final LiveCapture _live = LiveCapture();

  bool get _test =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  CaptureStage _stageFromStore(RecordStoreState state) {
    if (state.pendingPhoto == null) return CaptureStage.live;
    if (state.pendingResult != null) {
      return CaptureStage.inlineResult;
    }
    return CaptureStage.pickRegion;
  }

  void _applyStageFromStore(RecordStoreState store, CaptureStage next) {
    final capture = ref.read(captureControllerProvider.notifier);
    final preview = ref.read(previewTransformProvider.notifier);
    capture.setBusy(false);
    if (next == CaptureStage.live) {
      preview.setLocked(false);
      capture.setShownLines(0);
    } else {
      _offFlash();
      final photo = store.pendingPhoto;
      if (photo != null) {
        preview.setImageSize(
          Size(photo.width.toDouble(), photo.height.toDouble()),
        );
      }
      if (next == CaptureStage.inlineResult) {
        preview.setLocked(true);
        capture.setShownLines(
          store.pendingLines.where((line) => line.box != null).length,
        );
      } else {
        preview.setLocked(false);
        capture.setShownLines(0);
      }
    }
  }

  Future<void> _copyLine(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.copiedLine)));
  }

  void _syncStageFromStoreIfNeeded() {
    final capture = ref.read(captureControllerProvider);
    if (capture.busy || capture.stage == CaptureStage.processing) return;
    final route = ModalRoute.of(context);
    if (route?.isCurrent != true) return;
    final state = ref.read(recordStoreProvider);
    final next = _stageFromStore(state);
    final captureNotifier = ref.read(captureControllerProvider.notifier);
    if (capture.stage == CaptureStage.live && next != CaptureStage.live) {
      _applyStageFromStore(state, next);
      captureNotifier.setStage(next);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncStageFromStoreIfNeeded();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncStageFromStoreIfNeeded();
  }

  CropRegion _crop(RecordStoreState store, double viewAspect) {
    final frame = store.currentFrame;
    final forView = CropRegion.defaultForAspect(
      frame.aspect,
      viewAspect: viewAspect,
    );
    final pending = store.pendingCrop;
    if (pending == null) return forView;
    if (pending.matchesStockDefault(frame.aspect)) return forView;
    return pending;
  }

  Future<void> _pick(RecordStore actions, {required bool camera}) async {
    final ok = await actions.takePhoto(camera: camera);
    if (!ok || !mounted) return;
    _offFlash();
    _adoptPhoto(ref.read(recordStoreProvider));
    ref
        .read(captureControllerProvider.notifier)
        .setStage(CaptureStage.pickRegion);
  }

  Future<void> _shutter(RecordStore actions) async {
    if (actions.engine.pickPhoto != null) {
      await _pick(actions, camera: true);
      return;
    }
    final bytes = await _live.shoot?.call();
    if (bytes == null || !mounted) return;
    await actions.useCapturedPhoto(bytes);
    if (!mounted) return;
    _offFlash();
    _adoptPhoto(ref.read(recordStoreProvider));
    ref
        .read(captureControllerProvider.notifier)
        .setStage(CaptureStage.pickRegion);
  }

  void _adoptPhoto(RecordStoreState store) {
    final photo = store.pendingPhoto;
    final preview = ref.read(previewTransformProvider.notifier);
    preview.reset();
    preview.setImageSize(
      Size((photo?.width ?? 0).toDouble(), (photo?.height ?? 0).toDouble()),
    );
    ref.read(captureControllerProvider.notifier).setShownLines(0);
  }

  void _toggleFlash() {
    final stage = ref.read(captureControllerProvider).stage;
    if (stage != CaptureStage.live) return;
    final capture = ref.read(captureControllerProvider.notifier);
    capture.setFlashOn(!ref.read(captureControllerProvider).flashOn);
  }

  void _offFlash() {
    final capture = ref.read(captureControllerProvider);
    if (!capture.flashOn) return;
    ref.read(captureControllerProvider.notifier).setFlashOn(false);
    unawaited(_live.setFlash?.call(false));
  }

  void _reselect(RecordStore actions) {
    final capture = ref.read(captureControllerProvider.notifier);
    final preview = ref.read(previewTransformProvider.notifier);
    capture.setCancel(true);
    _offFlash();
    actions.clearPending();
    preview.reset();
    preview.setLocked(false);
    capture.setShownLines(0);
    capture.setStage(CaptureStage.live);
  }

  void _recognizeAgain(RecordStore actions) {
    final capture = ref.read(captureControllerProvider.notifier);
    final preview = ref.read(previewTransformProvider.notifier);
    actions.clearRecognitionResult();
    preview.setLocked(false);
    capture.setShownLines(0);
    capture.setStage(CaptureStage.pickRegion);
  }

  Future<void> _recognize(RecordStore actions) async {
    final captureNotifier = ref.read(captureControllerProvider.notifier);
    final capture = ref.read(captureControllerProvider);
    if (capture.busy) return;
    captureNotifier.setBusy(true);
    captureNotifier.setCancel(false);
    captureNotifier.setShownLines(0);
    final previewEngine = ref.read(previewTransformProvider.notifier);
    final store = ref.read(recordStoreProvider);
    final view = previewEngine.engine.viewSize;
    final viewAspect = view.width > 0 && view.height > 0
        ? view.width / view.height
        : 1.0;
    final corners = previewEngine.imageCorners(_crop(store, viewAspect));
    previewEngine.setLocked(true);
    captureNotifier.setStage(CaptureStage.processing);
    await Future.wait([
      actions.finishRecognition(
        imageCorners: corners.length == 4 ? corners : null,
      ),
      Future<void>.delayed(
        _test ? Duration.zero : const Duration(milliseconds: 1200),
      ),
    ]);
    if (!mounted || ref.read(captureControllerProvider).cancel) {
      captureNotifier.setBusy(false);
      return;
    }
    final state = ref.read(recordStoreProvider);
    final id = state.pendingResult?.id;
    if (id == null) {
      captureNotifier.setBusy(false);
      return;
    }
    final lines = state.pendingLines.where((line) => line.box != null).toList();
    for (var i = 0; i < lines.length; i++) {
      if (!mounted || ref.read(captureControllerProvider).cancel) break;
      captureNotifier.setShownLines(i + 1);
      if (!_test) {
        await Future<void>.delayed(const Duration(milliseconds: 180));
      }
    }
    if (!mounted || ref.read(captureControllerProvider).cancel) {
      captureNotifier.setBusy(false);
      return;
    }
    captureNotifier.setStage(CaptureStage.inlineResult);
    try {
      await actions.savePending(retainCapturePreview: true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.recordSaveFailed)));
        captureNotifier.setStage(CaptureStage.inlineResult);
      }
      captureNotifier.setBusy(false);
      return;
    }
    captureNotifier.setBusy(false);
  }

  Future<void> _saveCrop(RecordStore actions) async {
    final captureNotifier = ref.read(captureControllerProvider.notifier);
    final capture = ref.read(captureControllerProvider);
    if (capture.busy) return;
    captureNotifier.setBusy(true);
    final previewEngine = ref.read(previewTransformProvider.notifier);
    final store = ref.read(recordStoreProvider);
    final view = previewEngine.engine.viewSize;
    final viewAspect = view.width > 0 && view.height > 0
        ? view.width / view.height
        : 1.0;
    final corners = previewEngine.imageCorners(_crop(store, viewAspect));
    previewEngine.setLocked(true);
    try {
      await actions.saveCroppedPhoto(
        imageCorners: corners.length == 4 ? corners : null,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.recordSaveFailed)));
      }
      previewEngine.setLocked(false);
      captureNotifier.setBusy(false);
      return;
    }
    if (!mounted) return;
    previewEngine.reset();
    previewEngine.setLocked(false);
    captureNotifier.setShownLines(0);
    captureNotifier.setStage(CaptureStage.live);
    captureNotifier.setBusy(false);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(recordStoreProvider);
    ref.watch(previewTransformProvider);
    final capture = ref.watch(captureControllerProvider);
    final store = ref.read(recordStoreProvider);
    final actions = ref.read(recordStoreProvider.notifier);
    final previewEngine = ref.read(previewTransformProvider.notifier).engine;
    final previewLocked = ref.watch(previewTransformProvider).locked;
    final l10n = context.l10n;
    final stage = capture.stage;
    final photoLoading = store.pendingPhotoLoading;
    final showTabs =
        widget.showTemplates &&
        !photoLoading &&
        (stage == CaptureStage.live || stage == CaptureStage.pickRegion);
    final statusLabel = switch (stage) {
      CaptureStage.processing => l10n.captureStatusProcessing,
      CaptureStage.inlineResult => l10n.captureStatusComplete,
      _ when photoLoading => l10n.processingTitle,
      _ => null,
    };

    final factor = AppFormFactorScope.of(context);
    final tablet = factor == AppFormFactor.tablet;
    final duoOuter = factor == AppFormFactor.duoOuter;
    final duoInner = factor == AppFormFactor.duoInner;
    final chromeInset = duoOuter || duoInner
        ? ShellLayout.duoOuterPadding
        : 24.0;
    final previewInset = duoOuter
        ? chromeInset
        : chromeInset - kCapturePreviewBleed;
    final slotHeight = duoOuter
        ? ShellLayout.duoOuterViewfinderHeight
        : duoInner
        ? ShellLayout.duoInnerViewfinderHeight
        : kCaptureSlotHeight;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final pinLiveActions =
        tablet &&
        stage == CaptureStage.live &&
        widget.allowCamera &&
        supportsCamera;
    final scrollBottom = pinLiveActions
        ? 8.0
        : tablet
        ? 24 + bottomInset
        : 24 + AppShell.barHeight + AppShell.barGap + bottomInset;

    final preview = Padding(
            padding: EdgeInsets.symmetric(horizontal: previewInset),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final viewAspect = constraints.maxWidth / slotHeight;
                final colors = context.palette;
                return Stack(
                  children: [
                    CaptureStageView(
                      height: slotHeight,
                      bytes: store.pendingPhoto?.bytes,
                      crop: _crop(store, viewAspect),
                      preview: previewEngine,
                      scanning: stage == CaptureStage.processing,
                      lines: store.pendingLines,
                      shownLines: capture.shownLines,
                      imageQuad: store.imageQuad ?? const [],
                      ocrImageSpace: store.ocrImageSpace,
                      ocrCropOnImage: store.ocrCropOnImage,
                      gestures:
                          !previewLocked &&
                          (stage == CaptureStage.live ||
                              stage == CaptureStage.pickRegion),
                      onCropChanged: previewLocked
                          ? null
                          : actions.setPendingCrop,
                      liveCapture: stage == CaptureStage.live ? _live : null,
                      flashControl:
                          stage == CaptureStage.live &&
                          widget.allowCamera &&
                          supportsCamera &&
                          store.pendingPhoto?.bytes == null,
                      flashOn: capture.flashOn,
                      onFlashToggle: _toggleFlash,
                      onLineTap: stage == CaptureStage.inlineResult
                          ? (text) => _copyLine(text)
                          : null,
                    ),
                    if (photoLoading)
                      Positioned.fill(
                        child: ColoredBox(
                          color: colors.cameraSurface.withValues(alpha: 0.92),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: colors.brand,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  l10n.processingTitle,
                                  style: AppText.chinese(
                                    size: 14,
                                    color: colors.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          );

    if (duoInner) {
      return DuoHinge(
        left: Column(
          children: [
            DuoTopNav(location: GoRouterState.of(context).uri.path),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final frameWidth =
                      constraints.maxWidth - ShellLayout.duoOuterPadding * 2;
                  final width = frameWidth < ShellLayout.duoInnerViewfinderWidth
                      ? frameWidth
                      : ShellLayout.duoInnerViewfinderWidth;
                  final height =
                      constraints.maxHeight <
                          ShellLayout.duoInnerViewfinderHeight
                      ? constraints.maxHeight
                      : ShellLayout.duoInnerViewfinderHeight;
                  return Center(
                    child: SizedBox(width: width, height: height, child: preview),
                  );
                },
              ),
            ),
          ],
        ),
        right: Padding(
          padding: EdgeInsets.fromLTRB(chromeInset, 12, chromeInset, 16),
          child: Column(
            children: [
              if (showTabs)
                FrameTabs(onOpenCatalog: () => context.push('/frames'))
              else if (statusLabel != null)
                CaptureStatusBar(label: statusLabel),
              const Spacer(),
              _stageActions(actions, stage),
              if (stage == CaptureStage.live) ...[
                const SizedBox(height: kCaptureChromeGap),
                PrivacyNotice(l10n.localOcrNotice),
              ],
            ],
          ),
        ),
      );
    }

    final stageColumn = SingleChildScrollView(
      padding: EdgeInsets.only(top: 16, bottom: scrollBottom),
      child: Column(
        children: [
          preview,
          if (showTabs || statusLabel != null) ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: chromeInset),
              child: Column(
                children: [
                  const SizedBox(height: kCaptureChromeGap),
                  if (showTabs)
                    FrameTabs(onOpenCatalog: () => context.push('/frames'))
                  else
                    CaptureStatusBar(label: statusLabel!),
                ],
              ),
            ),
          ],
          if (!pinLiveActions)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: chromeInset),
              child: Column(
                children: [
                  const SizedBox(height: kCaptureChromeGap),
                  _stageActions(actions, stage),
                if (stage == CaptureStage.live) ...[
                  const SizedBox(height: kCaptureChromeGap),
                  PrivacyNotice(l10n.localOcrNotice),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    if (!tablet) return stageColumn;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ShellLayout.captureColumn),
        child: pinLiveActions
            ? Column(
                children: [
                  Expanded(child: stageColumn),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      chromeInset,
                      8,
                      chromeInset,
                      16 + bottomInset,
                    ),
                    child: Column(
                      children: [
                        PrivacyNotice(l10n.localOcrNotice),
                        const SizedBox(height: kCaptureChromeGap),
                        _liveActionRow(actions),
                      ],
                    ),
                  ),
                ],
              )
            : stageColumn,
      ),
    );
  }

  Widget _stageActions(RecordStore actions, CaptureStage stage) {
    final store = ref.read(recordStoreProvider);
    final l10n = context.l10n;
    return switch (stage) {
      CaptureStage.live =>
        widget.allowCamera && supportsCamera
            ? _liveActionRow(actions)
            : SspButton(
                label: widget.allowCamera
                    ? l10n.choosePhoto
                    : l10n.desktopChoose,
                kind: SspButtonKind.primary,
                height: kCaptureButtonHeight,
                onPressed: () => _pick(actions, camera: false),
              ),
      CaptureStage.pickRegion => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SspButton(
            label: store.currentFrame.group.supportsOcr
                ? l10n.startRecognition
                : l10n.saveCrop,
            kind: SspButtonKind.primary,
            height: kCaptureButtonHeight,
            onPressed: () => store.currentFrame.group.supportsOcr
                ? _recognize(actions)
                : _saveCrop(actions),
          ),
          const SizedBox(height: kCaptureButtonGap),
          SspButton(
            label: l10n.reselectPhoto,
            height: kCaptureButtonHeight,
            onPressed: () => _reselect(actions),
          ),
        ],
      ),
      CaptureStage.processing => SspButton(
        label: l10n.cancelProcessing,
        height: kCaptureButtonHeight,
        onPressed: () {
          ref.read(captureControllerProvider.notifier).setCancel(true);
          ref.read(previewTransformProvider.notifier).setLocked(false);
          ref
              .read(captureControllerProvider.notifier)
              .setStage(CaptureStage.pickRegion);
        },
      ),
      CaptureStage.inlineResult => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SspButton(
            label: l10n.viewDetail,
            kind: SspButtonKind.primary,
            height: kCaptureButtonHeight,
            onPressed: () {
              final recordId = store.pendingResult?.id;
              if (recordId != null) {
                context.push('/records/$recordId');
              }
            },
          ),
          const SizedBox(height: kCaptureButtonGap),
          Row(
            children: [
              Expanded(
                child: SspButton(
                  label: l10n.reselectPhoto,
                  height: kCaptureButtonHeight,
                  onPressed: () => _reselect(actions),
                ),
              ),
              const SizedBox(width: kCaptureChromeGap),
              Expanded(
                child: SspButton(
                  label: l10n.recognizeAgain,
                  height: kCaptureButtonHeight,
                  onPressed: () => _recognizeAgain(actions),
                ),
              ),
            ],
          ),
        ],
      ),
    };
  }

  Widget _liveActionRow(RecordStore actions) {
    final l10n = context.l10n;
    return SizedBox(
      height: kCaptureActionRowHeight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CaptureAction(
            icon: 'images',
            label: l10n.album,
            onTap: () => _pick(actions, camera: false),
          ),
          ShutterButton(onTap: () => _shutter(actions)),
          CaptureAction(
            icon: 'switch_camera',
            label: l10n.switchCamera,
            onTap: () => _live.flipCamera?.call(),
          ),
        ],
      ),
    );
  }
}
