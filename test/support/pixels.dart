import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:flutter_test/flutter_test.dart';

/// What [finder]'s widget paints, as raw RGBA at 4 bytes a pixel, with its width in pixels.
Future<({Uint8List rgba, int width})> pixelsOf(WidgetTester tester, Finder finder) async {
  final image = (await tester.runAsync(() => captureImage(tester.element(finder))))!;
  final rgba = (await tester.runAsync(image.toByteData))!.buffer.asUint8List();
  final width = image.width;
  image.dispose();

  return (rgba: rgba, width: width);
}

/// The pixel at [point], in physical pixels, as RGBA packed into one int.
int rgbaAt(({Uint8List rgba, int width}) pixels, Offset point) =>
    ByteData.sublistView(pixels.rgba)
        .getUint32((point.dy.round() * pixels.width + point.dx.round()) * 4);

/// The opaque colour at [point], in physical pixels.
Color colourAt(({Uint8List rgba, int width}) pixels, Offset point) =>
    Color(rgbaAt(pixels, point) >>> 8 | 0xFF000000);
