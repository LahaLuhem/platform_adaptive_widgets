import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// How the one text or icon in [content] is painted, inherited style included. An icon is text too.
TextStyle paintedStyle(WidgetTester tester, Finder content) => tester
    .widget<RichText>(
      find.descendant(of: content, matching: find.byType(RichText), matchRoot: true),
    )
    .text
    .style!;

/// How [label] is painted, inherited style included.
TextStyle labelStyle(WidgetTester tester, String label) =>
    paintedStyle(tester, find.text(label).last);

/// The colour [icon] is painted in, inherited or its own.
int iconArgb(WidgetTester tester, IconData icon) => argbOf(paintedStyle(tester, find.byIcon(icon)));

int argbOf(TextStyle textStyle) => textStyle.color!.toARGB32();

int weightOf(TextStyle textStyle) => (textStyle.fontWeight ?? FontWeight.normal).value;
