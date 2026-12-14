import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'font_gate_stub.dart' if (dart.library.io) 'font_gate_io.dart';

abstract final class AppText {
  static TextStyle chinese({
    required double size,
    FontWeight weight = FontWeight.w400,
    double? height,
    Color? color,
    double? letterSpacing,
  }) {
    final style = TextStyle(
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: color,
      letterSpacing: letterSpacing,
    );
    if (!allowGoogleFonts) return style;
    return GoogleFonts.notoSansSc(
      fontSize: size,
      fontWeight: weight,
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
    final style = TextStyle(
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: color,
      letterSpacing: letterSpacing,
    );
    if (!allowGoogleFonts) return style;
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: color,
      letterSpacing: letterSpacing,
    );
  }
}
