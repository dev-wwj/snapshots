import 'package:flutter/foundation.dart';

/// Phones and tablets can take a photo. Desktop and web only choose a file.
bool get supportsCamera {
  if (kIsWeb) return false;
  return switch (defaultTargetPlatform) {
    TargetPlatform.android || TargetPlatform.iOS => true,
    TargetPlatform.fuchsia ||
    TargetPlatform.linux ||
    TargetPlatform.macOS ||
    TargetPlatform.windows => false,
  };
}

/// macOS, Windows, and Linux use the desktop shell and file picker.
bool get isDesktop {
  if (kIsWeb) return false;
  return isDesktopPlatform(defaultTargetPlatform);
}

/// Desktop shell for these operating systems. Web is excluded by [isDesktop].
bool isDesktopPlatform(TargetPlatform platform) {
  return switch (platform) {
    TargetPlatform.linux ||
    TargetPlatform.macOS ||
    TargetPlatform.windows => true,
    TargetPlatform.android ||
    TargetPlatform.fuchsia ||
    TargetPlatform.iOS => false,
  };
}
