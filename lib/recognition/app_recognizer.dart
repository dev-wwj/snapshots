import 'package:flutter/foundation.dart';

import 'local_recognizer.dart';
import 'recognizer.dart';
import 'text_engine_stub.dart' if (dart.library.io) 'text_engine_io.dart';

/// Production recognizer. Tests keep injecting [MockRecognizer].
Recognizer createAppRecognizer() {
  if (kIsWeb) return const MockRecognizer();
  return LocalRecognizer(createTextEngine());
}
