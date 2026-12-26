import 'dart:typed_data';
import 'dart:ui' as ui;

/// Largest photo we store. Firestore documents can hold about 1 MB.
const int maxPhotoBytes = 700000;

/// Returns [bytes] unchanged if they fit, or a smaller copy of the photo.
Future<Uint8List> shrinkPhoto(Uint8List bytes, {int maxBytes = maxPhotoBytes}) async {
  if (bytes.length <= maxBytes) return bytes;

  for (final width in const [800, 640, 480, 360, 240]) {
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: width,
      allowUpscaling: false,
    );
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
    frame.image.dispose();
    codec.dispose();

    if (data != null && data.lengthInBytes <= maxBytes) {
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    }
  }
  throw const FormatException('The photo is too large to store');
}
