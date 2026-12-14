import 'package:flutter/material.dart';

/// Semantic colors for one appearance. Values match the Penpot Light and Dark boards.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brightness,
    required this.canvas,
    required this.surface,
    required this.surfaceSubtle,
    required this.surfaceSelected,
    required this.action,
    required this.onAction,
    required this.brand,
    required this.ink,
    required this.muted,
    required this.tertiary,
    required this.border,
    required this.warningBackground,
    required this.warningText,
    required this.cameraSurface,
    required this.cameraText,
    required this.cameraMuted,
    required this.switchOff,
    required this.frame,
    required this.captureGlass,
    required this.captureBorder,
    required this.contour,
    required this.scanHot,
    required this.labelChip,
    required this.labelChipText,
    required this.navGlass,
    required this.navGlassStroke,
    required this.mediaPreviewScrim,
    required this.mediaPreviewTitle,
    required this.navBarShadow,
  });

  final Brightness brightness;
  final Color canvas;
  final Color surface;
  final Color surfaceSubtle;
  final Color surfaceSelected;
  final Color action;
  final Color onAction;
  final Color brand;
  final Color ink;
  final Color muted;
  final Color tertiary;
  final Color border;
  final Color warningBackground;
  final Color warningText;
  final Color cameraSurface;
  final Color cameraText;
  final Color cameraMuted;
  final Color switchOff;
  final Color frame;
  final Color captureGlass;
  final Color captureBorder;
  final Color contour;
  final Color scanHot;
  final Color labelChip;
  final Color labelChipText;
  final Color navGlass;
  final Color navGlassStroke;
  final Color mediaPreviewScrim;
  final Color mediaPreviewTitle;
  final Color navBarShadow;

  static const light = AppPalette(
    brightness: Brightness.light,
    canvas: Color(0xFFF4F7F6),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFEDF2F0),
    surfaceSelected: Color(0xFFE0F1EB),
    action: Color(0xFF087F70),
    onAction: Color(0xFFFFFFFF),
    brand: Color(0xFF2BCBAE),
    ink: Color(0xFF162E2B),
    muted: Color(0xFF627772),
    tertiary: Color(0xFF8A9B96),
    border: Color(0xFFDCE5E1),
    warningBackground: Color(0xFFFFF2D9),
    warningText: Color(0xFF946015),
    cameraSurface: Color(0xFFFFFFFF),
    cameraText: Color(0xFF162E2B),
    cameraMuted: Color(0xFF627772),
    switchOff: Color(0xFFD5DDD9),
    frame: Color(0xFFE7EEEC),
    captureGlass: Color(0x80FFFFFF),
    captureBorder: Color(0x8C087F70),
    contour: Color(0xB3087F70),
    scanHot: Color(0xFF087F70),
    labelChip: Color(0xFFE0F1EB),
    labelChipText: Color(0xFF087F70),
    navGlass: Color(0x9EFFFFFF),
    navGlassStroke: Color(0xB3FFFFFF),
    mediaPreviewScrim: Color(0xEB162E2B),
    mediaPreviewTitle: Color(0xFFF2F8F5),
    navBarShadow: Color(0x1A162E2B),
  );

  static const dark = AppPalette(
    brightness: Brightness.dark,
    canvas: Color(0xFF0E1A18),
    surface: Color(0xFF162E2B),
    surfaceSubtle: Color(0xFF1C3834),
    surfaceSelected: Color(0xFF143F38),
    action: Color(0xFF2BCBAE),
    onAction: Color(0xFFFFFFFF),
    brand: Color(0xFF2BCBAE),
    ink: Color(0xFFF2F8F5),
    muted: Color(0xFF9BB0AA),
    tertiary: Color(0xFF6E8580),
    border: Color(0xFF2A4540),
    warningBackground: Color(0xFF3A2E16),
    warningText: Color(0xFFF0C27A),
    cameraSurface: Color(0xFF132B28),
    cameraText: Color(0xFFF2F8F5),
    cameraMuted: Color(0xFFB3C9C1),
    switchOff: Color(0xFF2A4540),
    frame: Color(0xFF0A1211),
    captureGlass: Color(0x73F4F7F6),
    captureBorder: Color(0x73F2F8F5),
    contour: Color(0x9EF2F8F5),
    scanHot: Color(0xFF2BCBAE),
    labelChip: Color(0xFF12332F),
    labelChipText: Color(0xFF2BCBAE),
    navGlass: Color(0xB8162E2B),
    navGlassStroke: Color(0x1FFFFFFF),
    mediaPreviewScrim: Color(0xEB162E2B),
    mediaPreviewTitle: Color(0xFFF2F8F5),
    navBarShadow: Color(0x1A000000),
  );

  @override
  AppPalette copyWith({
    Brightness? brightness,
    Color? canvas,
    Color? surface,
    Color? surfaceSubtle,
    Color? surfaceSelected,
    Color? action,
    Color? onAction,
    Color? brand,
    Color? ink,
    Color? muted,
    Color? tertiary,
    Color? border,
    Color? warningBackground,
    Color? warningText,
    Color? cameraSurface,
    Color? cameraText,
    Color? cameraMuted,
    Color? switchOff,
    Color? frame,
    Color? captureGlass,
    Color? captureBorder,
    Color? contour,
    Color? scanHot,
    Color? labelChip,
    Color? labelChipText,
    Color? navGlass,
    Color? navGlassStroke,
    Color? mediaPreviewScrim,
    Color? mediaPreviewTitle,
    Color? navBarShadow,
  }) {
    return AppPalette(
      brightness: brightness ?? this.brightness,
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      surfaceSelected: surfaceSelected ?? this.surfaceSelected,
      action: action ?? this.action,
      onAction: onAction ?? this.onAction,
      brand: brand ?? this.brand,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      tertiary: tertiary ?? this.tertiary,
      border: border ?? this.border,
      warningBackground: warningBackground ?? this.warningBackground,
      warningText: warningText ?? this.warningText,
      cameraSurface: cameraSurface ?? this.cameraSurface,
      cameraText: cameraText ?? this.cameraText,
      cameraMuted: cameraMuted ?? this.cameraMuted,
      switchOff: switchOff ?? this.switchOff,
      frame: frame ?? this.frame,
      captureGlass: captureGlass ?? this.captureGlass,
      captureBorder: captureBorder ?? this.captureBorder,
      contour: contour ?? this.contour,
      scanHot: scanHot ?? this.scanHot,
      labelChip: labelChip ?? this.labelChip,
      labelChipText: labelChipText ?? this.labelChipText,
      navGlass: navGlass ?? this.navGlass,
      navGlassStroke: navGlassStroke ?? this.navGlassStroke,
      mediaPreviewScrim: mediaPreviewScrim ?? this.mediaPreviewScrim,
      mediaPreviewTitle: mediaPreviewTitle ?? this.mediaPreviewTitle,
      navBarShadow: navBarShadow ?? this.navBarShadow,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      brightness: t < 0.5 ? brightness : other.brightness,
      canvas: mix(canvas, other.canvas),
      surface: mix(surface, other.surface),
      surfaceSubtle: mix(surfaceSubtle, other.surfaceSubtle),
      surfaceSelected: mix(surfaceSelected, other.surfaceSelected),
      action: mix(action, other.action),
      onAction: mix(onAction, other.onAction),
      brand: mix(brand, other.brand),
      ink: mix(ink, other.ink),
      muted: mix(muted, other.muted),
      tertiary: mix(tertiary, other.tertiary),
      border: mix(border, other.border),
      warningBackground: mix(warningBackground, other.warningBackground),
      warningText: mix(warningText, other.warningText),
      cameraSurface: mix(cameraSurface, other.cameraSurface),
      cameraText: mix(cameraText, other.cameraText),
      cameraMuted: mix(cameraMuted, other.cameraMuted),
      switchOff: mix(switchOff, other.switchOff),
      frame: mix(frame, other.frame),
      captureGlass: mix(captureGlass, other.captureGlass),
      captureBorder: mix(captureBorder, other.captureBorder),
      contour: mix(contour, other.contour),
      scanHot: mix(scanHot, other.scanHot),
      labelChip: mix(labelChip, other.labelChip),
      labelChipText: mix(labelChipText, other.labelChipText),
      navGlass: mix(navGlass, other.navGlass),
      navGlassStroke: mix(navGlassStroke, other.navGlassStroke),
      mediaPreviewScrim: mix(mediaPreviewScrim, other.mediaPreviewScrim),
      mediaPreviewTitle: mix(mediaPreviewTitle, other.mediaPreviewTitle),
      navBarShadow: mix(navBarShadow, other.navBarShadow),
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}

/// Render color for a monochrome icon glyph.
enum IconTone {
  action,
  ink,
  muted,
  tertiary,
  brand,
  onAction,
  cameraMuted,
  cameraText;

  Color of(AppPalette palette) => switch (this) {
    IconTone.action => palette.action,
    IconTone.ink => palette.ink,
    IconTone.muted => palette.muted,
    IconTone.tertiary => palette.tertiary,
    IconTone.brand => palette.brand,
    IconTone.onAction => palette.onAction,
    IconTone.cameraMuted => palette.cameraMuted,
    IconTone.cameraText => palette.cameraText,
  };
}
