import 'package:flutter/material.dart';

import 'package:snapshots/domain/store/record_store_state.dart';
import 'package:snapshots/recognition/ocr_document.dart';

/// UI-facing accessors for [RecordStoreState] (Flutter / OCR types stay out of domain).
extension RecordStoreStateUi on RecordStoreState {
  Locale? get locale =>
      languageCode == null ? null : Locale(languageCode!);

  ThemeMode get themeMode => switch (appearanceCode) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  List<OcrLine> get pendingLines {
    final revisions = pendingResult?.revisions ?? const [];
    for (final revision in revisions.reversed) {
      final lines = revision.detailedLines;
      if (lines != null) return lines;
    }
    return const [];
  }
}