import 'dart:io';

bool get useBundledFonts =>
    Platform.environment['SNAPSHOT_SCREENSHOTS'] == '1' ||
    !Platform.environment.containsKey('FLUTTER_TEST');

/// Store captures run under the software test renderer, which deadlocks on
/// [BackdropFilter]. The bar keeps its glass fill.
bool get storeScreenshot =>
    Platform.environment['SNAPSHOT_SCREENSHOTS'] == '1';
