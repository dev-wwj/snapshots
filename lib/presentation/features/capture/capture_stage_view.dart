import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:snapshots/domain/capture/crop_region.dart';
import 'package:snapshots/data/preview_transform.dart';
import 'package:snapshots/platform/capture_capability.dart';
import 'package:snapshots/recognition/ocr_box_mapper.dart';
import 'package:snapshots/recognition/ocr_document.dart';
import 'package:snapshots/recognition/quad_map.dart';
import 'package:snapshots/theme/app_colors.dart';
import 'package:snapshots/presentation/features/capture/capture_flash_button.dart';
import 'convex_quad_frame.dart';
import 'package:snapshots/presentation/shared/media/ocr_line_label_layout.dart';
import 'scan_matrix.dart';

/// Shoots a still from the live preview already on screen.
class LiveCapture {
  Future<Uint8List?> Function()? shoot;
  VoidCallback? flipCamera;
  Future<void> Function(bool on)? setFlash;
}

/// One preview for viewfinder, region adjust, and recognition.
/// The dot grid covers the preview and is masked by the convex frame.
class CaptureStageView extends StatelessWidget {
  const CaptureStageView({
    super.key,
    required this.height,
    required this.crop,
    required this.preview,
    this.bytes,
    this.scanning = false,
    this.lines = const [],
    this.shownLines = 0,
    this.imageQuad = const [],
    this.ocrImageSpace = OcrImageSpace.fullPhoto,
    this.ocrCropOnImage,
    this.gestures = false,
    this.onCropChanged,
    this.liveCapture,
    this.flashControl = false,
    this.flashOn = false,
    this.onFlashToggle,
    this.onLineTap,
  });

  final double height;
  final Uint8List? bytes;
  final CropRegion crop;
  final PreviewTransform preview;
  final bool scanning;
  final List<OcrLine> lines;
  final int shownLines;
  final List<Offset> imageQuad;
  final OcrImageSpace ocrImageSpace;
  final Rect? ocrCropOnImage;
  final bool gestures;
  final ValueChanged<CropRegion>? onCropChanged;
  final LiveCapture? liveCapture;
  final bool flashControl;
  final bool flashOn;
  final VoidCallback? onFlashToggle;
  final ValueChanged<String>? onLineTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Container(
          decoration: BoxDecoration(
            color: colors.cameraSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.captureBorder),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(19),
            child: LayoutBuilder(
            builder: (context, constraints) {
              final view = Size(constraints.maxWidth, constraints.maxHeight);
              preview.viewSize = view;
              return Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.hardEdge,
                children: [
                  if (bytes != null)
                    _positionedPhoto(
                      bytes!,
                      view,
                      MediaQuery.devicePixelRatioOf(context),
                    )
                  else
                    _LiveCamera(capture: liveCapture, flashOn: flashOn),
                  if (scanning)
                    ClipPath(
                      clipper: _FrameMask(crop),
                      child: const _ScanBand(),
                    ),
                  if (shownLines > 0 && lines.any((l) => l.box != null))
                    CustomPaint(
                      painter: _LinePainter(
                        lines: lines,
                        shown: shownLines,
                        imageQuad: imageQuad,
                        ocrImageSpace: ocrImageSpace,
                        ocrCropOnImage: ocrCropOnImage,
                        preview: preview,
                        fill: colors.surfaceSelected.withValues(alpha: 0.9),
                        ink: colors.ink,
                      ),
                    ),
                  IgnorePointer(child: ConvexQuadFrame(crop: crop)),
                  if (gestures)
                    _PreviewGestures(
                      crop: crop,
                      preview: preview,
                      onCropChanged: onCropChanged,
                    ),
                  if (onLineTap != null && !gestures)
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTapUp: (details) {
                          final text = _ocrLineAt(
                            point: details.localPosition,
                            lines: lines,
                            shown: shownLines,
                            imageQuad: imageQuad,
                            ocrImageSpace: ocrImageSpace,
                            ocrCropOnImage: ocrCropOnImage,
                            preview: preview,
                          );
                          if (text != null) onLineTap!(text);
                        },
                      ),
                    ),
                  if (flashControl && onFlashToggle != null)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: CaptureFlashButton(
                        on: flashOn,
                        onPressed: onFlashToggle!,
                      ),
                    ),
                ],
              );
            },
          ),
          ),
        ),
    );
  }

  Widget _positionedPhoto(Uint8List bytes, Size view, double dpr) {
    if (preview.imageSize.width <= 0 || preview.imageSize.height <= 0) {
      return Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true);
    }
    final scale = preview.displayScale;
    final width = preview.imageSize.width * scale;
    final height = preview.imageSize.height * scale;
    final cacheWidth = (width * dpr).round().clamp(1, 8192);
    final cacheHeight = (height * dpr).round().clamp(1, 8192);
    return Positioned(
      left: view.width / 2 + preview.pan.dx - width / 2,
      top: view.height / 2 + preview.pan.dy - height / 2,
      width: width,
      height: height,
      child: Transform.rotate(
        angle: preview.rotation,
        filterQuality: FilterQuality.medium,
        child: Image.memory(
          bytes,
          fit: BoxFit.fill,
          gaplessPlayback: true,
          cacheWidth: cacheWidth,
          cacheHeight: cacheHeight,
        ),
      ),
    );
  }
}

class _FrameMask extends CustomClipper<Path> {
  const _FrameMask(this.crop);

  final CropRegion crop;

  @override
  Path getClip(Size size) {
    final px = crop.toPixel(size);
    return Path()
      ..moveTo(px[0].dx, px[0].dy)
      ..lineTo(px[1].dx, px[1].dy)
      ..lineTo(px[2].dx, px[2].dy)
      ..lineTo(px[3].dx, px[3].dy)
      ..close();
  }

  @override
  bool shouldReclip(covariant _FrameMask oldClipper) => oldClipper.crop != crop;
}

class _ScanBand extends StatefulWidget {
  const _ScanBand();

  @override
  State<_ScanBand> createState() => _ScanBandState();
}

class _ScanBandState extends State<_ScanBand> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    if (!WidgetsBinding.instance.runtimeType.toString().contains('Test')) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final bandHeight = (constraints.maxHeight * 0.28).clamp(48.0, 96.0);
            final span = constraints.maxHeight + bandHeight;
            return ScanMatrix(
              dot: colors.cameraText,
              hot: colors.scanHot,
              bandTop: -bandHeight + span * _controller.value,
              bandHeight: bandHeight,
            );
          },
        );
      },
    );
  }
}

class _PreviewGestures extends StatefulWidget {
  const _PreviewGestures({
    required this.crop,
    required this.preview,
    required this.onCropChanged,
  });

  final CropRegion crop;
  final PreviewTransform preview;
  final ValueChanged<CropRegion>? onCropChanged;

  @override
  State<_PreviewGestures> createState() => _PreviewGesturesState();
}

class _PreviewGesturesState extends State<_PreviewGestures> {
  static const _hit = CropRegion.handleHit;
  int? _corner;
  CropRegion? _startCrop;
  Offset? _origin;
  double _startScale = 1;
  double _startRotation = 0;
  bool _pinching = false;

  int? _hitCorner(Offset local) {
    final pixels = widget.crop.toPixel(widget.preview.viewSize);
    var nearest = -1;
    var best = _hit;
    for (var i = 0; i < pixels.length; i++) {
      final distance = (pixels[i] - local).distance;
      if (distance <= best) {
        best = distance;
        nearest = i;
      }
    }
    return nearest < 0 ? null : nearest;
  }

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      gestures: {
        _EagerScale: GestureRecognizerFactoryWithHandlers<_EagerScale>(
          _EagerScale.new,
          (recognizer) {
            recognizer.onStart = (details) {
              _pinching = false;
              _startScale = widget.preview.scale;
              _startRotation = widget.preview.rotation;
              _origin = details.localFocalPoint;
              _corner = _hitCorner(details.localFocalPoint);
              _startCrop = widget.crop;
            };
            recognizer.onUpdate = (details) {
              final origin = _origin;
              final start = _startCrop;
              if (origin == null || start == null) return;
              if (details.pointerCount >= 2 && widget.preview.imageSize.width > 0) {
                _pinching = true;
                _corner = null;
                widget.preview.applyPinch(
                  nextScale: _startScale * details.scale,
                  nextRotation: _startRotation + details.rotation,
                  focal: details.localFocalPoint,
                );
                return;
              }
              if (_pinching) return;
              final delta = details.localFocalPoint - origin;
              final corner = _corner;
              if (corner != null && widget.onCropChanged != null) {
                final current = start.corners[corner];
                final size = widget.preview.viewSize;
                if (size.width <= 0 || size.height <= 0) return;
                final next = start.withCorner(
                  corner,
                  Offset(
                    current.dx + delta.dx / size.width,
                    current.dy + delta.dy / size.height,
                  ),
                );
                if (next.isConvex) widget.onCropChanged!(next);
                return;
              }
              if (widget.preview.imageSize.width > 0) {
                widget.preview.panBy(details.focalPointDelta);
              }
            };
          },
        ),
      },
      child: const SizedBox.expand(),
    );
  }
}

class _EagerScale extends ScaleGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _LiveCamera extends StatefulWidget {
  const _LiveCamera({this.capture, this.flashOn = false});

  final LiveCapture? capture;
  final bool flashOn;

  @override
  State<_LiveCamera> createState() => _LiveCameraState();
}

class _LiveCameraState extends State<_LiveCamera> {
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  int _cameraIndex = 0;
  int _flashRequestId = 0;

  @override
  void initState() {
    super.initState();
    if (supportsCamera) _open();
  }

  Future<void> _open({CameraLensDirection prefer = CameraLensDirection.back}) async {
    try {
      _cameras = await availableCameras();
    } catch (_) {
      return;
    }
    if (!mounted || _cameras.isEmpty) return;
    _cameraIndex = _cameras.indexWhere((item) => item.lensDirection == prefer);
    if (_cameraIndex < 0) _cameraIndex = 0;
    await _startController(_cameras[_cameraIndex]);
  }

  @override
  void didUpdateWidget(covariant _LiveCamera oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.flashOn != widget.flashOn) {
      unawaited(_setFlash(widget.flashOn));
    }
  }

  bool get _torchAvailable {
    if (_cameras.isEmpty) return false;
    return _cameras[_cameraIndex].lensDirection ==
        CameraLensDirection.back;
  }

  Future<void> _setFlash(bool on) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    final requestId = ++_flashRequestId;
    final useTorch = on && _torchAvailable;
    try {
      await controller
          .setFlashMode(useTorch ? FlashMode.torch : FlashMode.off)
          .timeout(const Duration(seconds: 2));
    } catch (_) {
      // Torch may be unavailable or the call may time out.
    }
    if (!mounted || requestId != _flashRequestId) return;
  }

  Future<void> _startController(CameraDescription camera) async {
    _flashRequestId++;
    await _controller?.dispose();
    _controller = null;
    final controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
    );
    await controller.initialize();
    if (!mounted) {
      await controller.dispose();
      return;
    }
    widget.capture?.shoot = _shoot;
    widget.capture?.flipCamera = _flipCamera;
    await _setFlash(widget.flashOn);
    setState(() => _controller = controller);
  }

  void _flipCamera() {
    if (_cameras.length < 2) return;
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    _startController(_cameras[_cameraIndex]);
  }

  Future<Uint8List?> _shoot() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        controller.value.isTakingPicture) {
      return null;
    }
    try {
      final file = await controller.takePicture();
      return await file.readAsBytes();
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    if (widget.capture?.shoot != null) widget.capture!.shoot = null;
    if (widget.capture?.flipCamera != null) {
      widget.capture!.flipCamera = null;
    }
    if (widget.capture?.setFlash != null) {
      widget.capture!.setFlash = null;
    }
    _controller?.dispose();
    super.dispose();
  }

  bool _isLandscape(DeviceOrientation orientation) {
    return orientation == DeviceOrientation.landscapeLeft ||
        orientation == DeviceOrientation.landscapeRight;
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const ColoredBox(color: Colors.transparent);
    }
    return ValueListenableBuilder<CameraValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        if (!value.isInitialized || value.aspectRatio == 0) {
          return const ColoredBox(color: Colors.transparent);
        }
        // Match CameraPreview's display aspect. Android's previewSize is the
        // landscape sensor buffer; sizing that box in landscape stretches a
        // portrait texture. The texture must be laid out at this real size —
        // scaling a 1px box leaves the camera surface blank.
        final landscape = _isLandscape(value.deviceOrientation);
        final displayAspect = landscape ? value.aspectRatio : 1 / value.aspectRatio;
        return LayoutBuilder(
          builder: (context, constraints) {
            final slotWidth = constraints.maxWidth;
            final slotHeight = constraints.maxHeight;
            if (slotWidth <= 0 || slotHeight <= 0 || !displayAspect.isFinite) {
              return const SizedBox.shrink();
            }
            final slotAspect = slotWidth / slotHeight;
            final double width;
            final double height;
            if (slotAspect > displayAspect) {
              width = slotWidth;
              height = slotWidth / displayAspect;
            } else {
              height = slotHeight;
              width = slotHeight * displayAspect;
            }
            return ClipRect(
              child: OverflowBox(
                alignment: Alignment.center,
                minWidth: width,
                maxWidth: width,
                minHeight: height,
                maxHeight: height,
                child: CameraPreview(controller),
              ),
            );
          },
        );
      },
    );
  }
}

String? _ocrLineAt({
  required Offset point,
  required List<OcrLine> lines,
  required int shown,
  required List<Offset> imageQuad,
  required OcrImageSpace ocrImageSpace,
  required Rect? ocrCropOnImage,
  required PreviewTransform preview,
}) {
  final boxed = [for (final line in lines) if (line.box != null) line];
  final count = shown.clamp(0, boxed.length);
  for (var i = count - 1; i >= 0; i--) {
    final line = boxed[i];
    final box = line.box;
    if (box == null || line.text.isEmpty) continue;
    final viewPts = OcrBoxMapper.viewCorners(
      box: box,
      space: ocrImageSpace,
      preview: preview,
      imageQuad: imageQuad,
      cropOnImage: ocrCropOnImage,
    );
    if (viewPts == null || !_pointInPolygon(point, viewPts)) continue;
    return line.text;
  }
  return null;
}

bool _pointInPolygon(Offset point, List<Offset> polygon) {
  var inside = false;
  for (var i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
    final a = polygon[i];
    final b = polygon[j];
    final crosses = (a.dy > point.dy) != (b.dy > point.dy);
    if (!crosses) continue;
    final x = (b.dx - a.dx) * (point.dy - a.dy) / (b.dy - a.dy) + a.dx;
    if (point.dx < x) inside = !inside;
  }
  return inside;
}

class _LinePainter extends CustomPainter {
  _LinePainter({
    required this.lines,
    required this.shown,
    required this.imageQuad,
    required this.ocrImageSpace,
    required this.ocrCropOnImage,
    required this.preview,
    required this.fill,
    required this.ink,
  });

  final List<OcrLine> lines;
  final int shown;
  final List<Offset> imageQuad;
  final OcrImageSpace ocrImageSpace;
  final Rect? ocrCropOnImage;
  final PreviewTransform preview;
  final Color fill;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final boxed = [for (final line in lines) if (line.box != null) line];
    final count = shown.clamp(0, boxed.length);
    for (var i = 0; i < count; i++) {
      final line = boxed[i];
      final box = line.box;
      if (box == null || line.text.isEmpty) continue;
      final viewPts = OcrBoxMapper.viewCorners(
        box: box,
        space: ocrImageSpace,
        preview: preview,
        imageQuad: imageQuad,
        cropOnImage: ocrCropOnImage,
      );
      if (viewPts == null) continue;
      final path = Path()
        ..moveTo(viewPts[0].dx, viewPts[0].dy)
        ..lineTo(viewPts[1].dx, viewPts[1].dy)
        ..lineTo(viewPts[2].dx, viewPts[2].dy)
        ..lineTo(viewPts[3].dx, viewPts[3].dy)
        ..close();
      canvas.drawPath(path, Paint()..color = fill);
      canvas.save();
      canvas.clipPath(path);
      final label = OcrLineLabelLayout.layout(
        text: line.text,
        viewPts: viewPts,
        color: ink,
      );
      if (label != null) {
        label.paint(canvas, line.text, ink);
      } else {
        OcrLineLabelLayout.paintBestEffort(canvas, line.text, viewPts, ink);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter oldDelegate) {
    return oldDelegate.shown != shown ||
        oldDelegate.lines != lines ||
        oldDelegate.imageQuad != imageQuad ||
        oldDelegate.preview.scale != preview.scale ||
        oldDelegate.preview.pan != preview.pan ||
        oldDelegate.preview.rotation != preview.rotation;
  }
}
