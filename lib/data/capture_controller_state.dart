import '../domain/capture/capture_stage.dart';

class CaptureControllerState {
  const CaptureControllerState({
    this.stage = CaptureStage.live,
    this.flashOn = true,
    this.busy = false,
    this.cancel = false,
    this.shownLines = 0,
  });

  final CaptureStage stage;
  final bool flashOn;
  final bool busy;
  final bool cancel;
  final int shownLines;

  CaptureControllerState copyWith({
    CaptureStage? stage,
    bool? flashOn,
    bool? busy,
    bool? cancel,
    int? shownLines,
  }) {
    return CaptureControllerState(
      stage: stage ?? this.stage,
      flashOn: flashOn ?? this.flashOn,
      busy: busy ?? this.busy,
      cancel: cancel ?? this.cancel,
      shownLines: shownLines ?? this.shownLines,
    );
  }
}