import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:snapshots/data/capture_controller_state.dart';
import 'package:snapshots/domain/capture/capture_stage.dart';

part 'capture_controller_provider.g.dart';

@Riverpod(keepAlive: true)
class CaptureController extends _$CaptureController {
  @override
  CaptureControllerState build() => const CaptureControllerState();

  void setStage(CaptureStage stage) => state = state.copyWith(stage: stage);

  void setFlashOn(bool value) => state = state.copyWith(flashOn: value);

  void setBusy(bool value) => state = state.copyWith(busy: value);

  void setCancel(bool value) => state = state.copyWith(cancel: value);

  void setShownLines(int value) => state = state.copyWith(shownLines: value);

  void resetForLive() {
    state = state.copyWith(
      stage: CaptureStage.live,
      busy: false,
      cancel: false,
      shownLines: 0,
    );
  }

  void applySync({
    required CaptureStage stage,
    required bool busy,
    required int shownLines,
    required bool flashOff,
  }) {
    state = state.copyWith(
      stage: stage,
      busy: busy,
      shownLines: shownLines,
      flashOn: flashOff ? false : state.flashOn,
    );
  }
}