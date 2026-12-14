import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:snapshots/domain/record/record_models.dart';
import 'package:snapshots/platform/capture_capability.dart';
import 'package:snapshots/recognition/app_recognizer.dart';
import 'package:snapshots/recognition/recognizer.dart';

part 'app_services_provider.g.dart';

@Riverpod(keepAlive: true)
Recognizer recognizer(Ref ref) => createAppRecognizer();

@Riverpod(keepAlive: true)
Duration recognitionDelay(Ref ref) => const Duration(milliseconds: 900);

@Riverpod(keepAlive: true)
PhotoPicker? photoPicker(Ref ref) => null;

@Riverpod(keepAlive: true)
bool recordStoreUseSampleData(Ref ref) => false;

@Riverpod(keepAlive: true)
bool appDesktop(Ref ref) => isDesktop;