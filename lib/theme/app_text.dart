import 'package:flutter/material.dart';

import 'font_gate_stub.dart' if (dart.library.io) 'font_gate_io.dart';

abstract final class AppText {
  static TextStyle chinese({
    required double size,
    FontWeight weight = FontWeight.w400,
    double? height,
    Color? color,
    double? letterSpacing,
  }) {
    return _style(
      family: 'Noto Sans SC',
      size: size,
      weight: weight,
      height: height,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle latin({
    required double size,
    FontWeight weight = FontWeight.w400,
    double? height,
    Color? color,
    double? letterSpacing,
  }) {
    return _style(
      family: 'Inter',
      size: size,
      weight: weight,
      height: height,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle _style({
    required String family,
    required double size,
    required FontWeight weight,
    double? height,
    Color? color,
    double? letterSpacing,
  }) {
    final bundled = useBundledFonts;
    return TextStyle(
      fontFamily: bundled ? family : null,
      fontVariations: bundled
          ? [FontVariation.weight(weight.value.toDouble())]
          : null,
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: color,
      letterSpacing: letterSpacing,
    );
  }
}
