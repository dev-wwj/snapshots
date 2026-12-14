import 'dart:io';

bool get allowGoogleFonts => !Platform.environment.containsKey('FLUTTER_TEST');
