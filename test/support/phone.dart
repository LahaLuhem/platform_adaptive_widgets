import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_test/flutter_test.dart';

const phoneSize = Size(390, 844);
const statusBarHeight = 47.0;
const homeBarHeight = 34.0;
const keyboardHeight = 336.0;

/// Gives the app a phone's screen, bars included, where flutter_test has a bare 800 by 600.
void usePhone(WidgetTester tester) {
  final view = tester.view;
  final barsViewPadding = FakeViewPadding(
    top: statusBarHeight * view.devicePixelRatio,
    bottom: homeBarHeight * view.devicePixelRatio,
  );
  view
    ..physicalSize = phoneSize * view.devicePixelRatio
    ..viewPadding = barsViewPadding
    ..padding = barsViewPadding;
  addTearDown(view.reset);
}

/// Opens the keyboard, which covers the home bar.
void openKeyboard(WidgetTester tester) {
  final view = tester.view;
  view
    ..viewInsets = FakeViewPadding(bottom: keyboardHeight * view.devicePixelRatio)
    ..padding = FakeViewPadding(top: view.padding.top);
}
