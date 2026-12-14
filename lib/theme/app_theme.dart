import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text.dart';

ThemeData buildAppTheme(AppPalette palette) {
  final text = AppText.chinese(size: 14, height: 1.5, color: palette.ink);
  final scheme = palette.brightness == Brightness.dark
      ? ColorScheme.dark(
          primary: palette.action,
          onPrimary: palette.onAction,
          surface: palette.surface,
          onSurface: palette.ink,
          secondary: palette.brand,
        )
      : ColorScheme.light(
          primary: palette.action,
          onPrimary: palette.onAction,
          surface: palette.surface,
          onSurface: palette.ink,
          secondary: palette.brand,
        );
  return ThemeData(
    useMaterial3: true,
    brightness: palette.brightness,
    scaffoldBackgroundColor: palette.canvas,
    fontFamily: text.fontFamily,
    colorScheme: scheme,
    extensions: [palette],
    textTheme: TextTheme(
      bodyMedium: text,
      titleLarge: AppText.chinese(
        size: 22,
        weight: FontWeight.w700,
        height: 1.5,
        color: palette.ink,
      ),
    ),
    splashColor: palette.surfaceSelected,
    highlightColor: Colors.transparent,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: palette.ink,
      contentTextStyle: AppText.chinese(size: 13, color: palette.surface),
    ),
  );
}
