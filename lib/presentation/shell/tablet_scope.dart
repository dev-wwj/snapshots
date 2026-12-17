import 'package:flutter/widgets.dart';

/// Layout numbers from Penpot `07 页面-iPad` (834×1194, rail 88).
class ShellLayout {
  const ShellLayout._();

  static const tabletShortestSide = 600.0;
  static const railWidth = 88.0;
  static const splitMaster = 320.0;
  static const contentMax = 680.0;
  static const captureColumn = 528.0;
  static const phoneColumn = 390.0;

  /// iPhone Duo cover, from Penpot `08 页面-iPhone Duo` (466×678).
  static const duoOuterWidth = 466.0;
  static const duoOuterHeight = 678.0;
  static const duoOuterPadding = 16.0;
  static const duoOuterViewfinderHeight = 360.0;

  /// iPhone Duo opened, landscape, hinge down the middle (890×626).
  static const duoInnerWidth = 890.0;
  static const duoInnerHeight = 626.0;
  static const duoHinge = 24.0;
  static const duoPane = 433.0;
  static const duoInnerViewfinderWidth = 401.0;
  static const duoInnerViewfinderHeight = 520.0;

  static bool isTabletSize(Size size) =>
      size.shortestSide >= tabletShortestSide;

  /// Closed Duo: wider and shorter than a regular phone.
  static bool isDuoOuterSize(Size size) {
    return size.width >= 430 &&
        size.width <= 510 &&
        size.height >= 640 &&
        size.height <= 730;
  }

  /// Open Duo: landscape pane pair, shorter than an iPad.
  static bool isDuoInnerSize(Size size) {
    return size.width >= 840 &&
        size.width <= 960 &&
        size.height >= 580 &&
        size.height <= 680;
  }
}
