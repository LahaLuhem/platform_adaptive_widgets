import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart' show PlatformApp;

/// Raw RGBA at 4 bytes a pixel, with how many pixels a row and a point take.
typedef Pixels = ({Uint8List rgba, int width, double perPoint});

/// What the whole screen shows.
Future<Pixels> screenPixels(WidgetTester tester) => pixelsOf(tester, find.byType(PlatformApp));

/// What the repaint boundary around [finder]'s widget paints.
Future<Pixels> pixelsOf(WidgetTester tester, Finder finder) async {
  final element = tester.element(finder);
  final image = (await tester.runAsync(() => captureImage(element)))!;
  final rgba = (await tester.runAsync(image.toByteData))!.buffer.asUint8List();
  final width = image.width;
  image.dispose();

  return (rgba: rgba, width: width, perPoint: _pixelsPerPoint(tester, element));
}

/// Only the screen itself is drawn at the device's ratio.
double _pixelsPerPoint(WidgetTester tester, Element element) {
  var boundaryRenderObject = element.renderObject;
  while (boundaryRenderObject != null && !boundaryRenderObject.isRepaintBoundary) {
    boundaryRenderObject = boundaryRenderObject.parent;
  }

  return boundaryRenderObject is RenderView ? tester.view.devicePixelRatio : 1;
}

/// The pixel at [point], as RGBA packed into one int.
int rgbaAt(Pixels pixels, Offset point) {
  final pixelOffset = point * pixels.perPoint;

  return ByteData.sublistView(pixels.rgba)
      .getUint32((pixelOffset.dy.round() * pixels.width + pixelOffset.dx.round()) * 4);
}

/// The opaque colour at [point].
Color colourAt(Pixels pixels, Offset point) => Color(rgbaAt(pixels, point) >>> 8 | 0xFF000000);
