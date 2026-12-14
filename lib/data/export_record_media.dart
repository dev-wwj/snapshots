import 'dart:io';

import 'package:share_plus/share_plus.dart';

Future<void> shareRecordImage(String filePath, {String? text}) async {
  await shareRecordMedia(imagePath: filePath, text: text);
}

Future<void> shareRecordMedia({String? imagePath, String? text}) async {
  final message = text?.trim() ?? '';
  final file = imagePath == null ? null : File(imagePath);
  if (file != null && file.existsSync()) {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: message.isEmpty ? null : message,
      ),
    );
    return;
  }
  if (message.isEmpty) return;
  await SharePlus.instance.share(ShareParams(text: message));
}