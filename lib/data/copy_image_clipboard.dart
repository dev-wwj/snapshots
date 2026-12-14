import 'dart:io';

import 'package:flutter/services.dart';

import 'package:path/path.dart' as p;
import 'package:super_clipboard/super_clipboard.dart';

enum ClipboardCopyKind { imageAndText, textOnly, failed }

/// Writes the image and text together when the platform clipboard allows it.
/// Otherwise writes the text alone.
Future<ClipboardCopyKind> copyImageAndText({
  String? imagePath,
  required String text,
}) async {
  final trimmed = text.trim();
  final file = imagePath == null ? null : File(imagePath);
  final hasImage = file != null && file.existsSync();
  if (hasImage) {
    try {
      final clipboard = SystemClipboard.instance;
      if (clipboard != null) {
        final bytes = await file.readAsBytes();
        final item = DataWriterItem(suggestedName: p.basename(file.path));
        item.add(_imageFormat(bytes)(bytes));
        if (trimmed.isNotEmpty) item.add(Formats.plainText(trimmed));
        await clipboard.write([item]);
        return ClipboardCopyKind.imageAndText;
      }
    } on Object {
      // Fall through to text.
    }
  }
  if (trimmed.isEmpty) return ClipboardCopyKind.failed;
  await Clipboard.setData(ClipboardData(text: trimmed));
  return ClipboardCopyKind.textOnly;
}

/// Writes an image file to the platform clipboard.
/// Returns false when this device cannot hold an image on the clipboard.
Future<bool> copyImageFileToClipboard(String filePath) async {
  try {
    final clipboard = SystemClipboard.instance;
    if (clipboard == null) return false;
    final file = File(filePath);
    if (!file.existsSync()) return false;
    final bytes = await file.readAsBytes();
    final item = DataWriterItem(suggestedName: p.basename(filePath));
    item.add(_imageFormat(bytes)(bytes));
    await clipboard.write([item]);
    return true;
  } on Object {
    return false;
  }
}

SimpleFileFormat _imageFormat(Uint8List bytes) {
  if (bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47) {
    return Formats.png;
  }
  if (bytes.length >= 6 &&
      bytes[0] == 0x47 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46) {
    return Formats.gif;
  }
  return Formats.jpeg;
}
