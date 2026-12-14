import 'dart:typed_data';

typedef PhotoPicker = Future<String?> Function({required bool camera});

class PendingPhoto {
  const PendingPhoto({
    this.bytes,
    this.sample = false,
    this.width = 0,
    this.height = 0,
  });

  final Uint8List? bytes;
  final bool sample;
  final int width;
  final int height;

  static const samplePhoto = PendingPhoto(sample: true);
}