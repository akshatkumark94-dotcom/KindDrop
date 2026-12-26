import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:food_app/services/photo_shrinker.dart';

/// Random pixels barely compress, so this makes a large PNG.
Future<Uint8List> noisyPhoto(int size) async {
  final random = Random(1);
  final pixels = Uint8List(size * size * 4);
  for (var i = 0; i < pixels.length; i++) {
    pixels[i] = i % 4 == 3 ? 255 : random.nextInt(256);
  }
  final done = Completer<ui.Image>();
  ui.decodeImageFromPixels(pixels, size, size, ui.PixelFormat.rgba8888, done.complete);
  final image = await done.future;
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

void main() {
  test('keeps a photo that already fits', () async {
    final small = Uint8List.fromList([1, 2, 3]);
    expect(await shrinkPhoto(small), same(small));
  });

  testWidgets('shrinks a photo that is too large', (tester) async {
    await tester.runAsync(() async {
      final large = await noisyPhoto(900);
      expect(large.length, greaterThan(maxPhotoBytes));

      final result = await shrinkPhoto(large);
      expect(result.length, lessThanOrEqualTo(maxPhotoBytes));

      final codec = await ui.instantiateImageCodec(result);
      final frame = await codec.getNextFrame();
      expect(frame.image.width, lessThan(900));
      expect(frame.image.width, frame.image.height);
    });
  });
}
