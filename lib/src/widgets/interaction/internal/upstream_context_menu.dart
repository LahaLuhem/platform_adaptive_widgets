import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show TextField;

import '/src/utils/design_language.dart';

// A field takes its menu as a function, which a widget class can't stand in for.
// ignore: avoid-returning-widgets
/// A field's default menu, called through the plain widget since upstream keeps it private.
@internal
Widget upstreamContextMenu(BuildContext context, EditableTextState editableTextState) =>
    switch (designLanguage) {
      .material => const TextField().contextMenuBuilder!(context, editableTextState),
      .cupertino => const CupertinoTextField().contextMenuBuilder!(context, editableTextState),
    };
