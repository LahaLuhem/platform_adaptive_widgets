import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoButtonSize;
import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';
import 'package:pmvvm/pmvvm.dart';

import '/features/catalog/data/enums/button_shape.dart';

/// The Buttons playground's editable state. The `cupertino…` fields feed `cupertinoButtonData`.
final class ButtonsDemoViewModel() extends ViewModel {
  var _shape = ButtonShape.child;
  var _emphasis = PlatformButtonEmphasis.high;
  var _actionKind = PlatformActionKind.normal;
  var _isPrinting = false;

  Color? _cupertinoColor;
  Color? _cupertinoForegroundColor;
  var _cupertinoPressedOpacity = kDefaultCupertinoButtonPressedOpacity;
  var _cupertinoSizeStyle = kDefaultCupertinoButtonSizeStyle;

  ButtonShape get shape => _shape;

  PlatformButtonEmphasis get emphasis => _emphasis;

  PlatformActionKind get actionKind => _actionKind;

  bool get isPrinting => _isPrinting;

  Color? get cupertinoColor => _cupertinoColor;

  Color? get cupertinoForegroundColor => _cupertinoForegroundColor;

  double get cupertinoPressedOpacity => _cupertinoPressedOpacity;

  CupertinoButtonSize get cupertinoSizeStyle => _cupertinoSizeStyle;

  Future<void> onButtonPressed(String label) =>
      showPlatformToast(context: context, message: '$label button pressed');

  Future<void> onPrintPressed() async {
    _isPrinting = true;
    notifyListeners();

    // A fake slow print, so the spinner shows.
    await Future<void>.delayed(const Duration(seconds: 2));
    _isPrinting = false;
    notifyListeners();

    if (!context.mounted) return;
    await showPlatformToast(context: context, message: 'Label printed');
  }

  void onShapeChanged(ButtonShape shape) {
    _shape = shape;
    notifyListeners();
  }

  void onEmphasisSelected(PlatformButtonEmphasis emphasis) {
    _emphasis = emphasis;
    notifyListeners();
  }

  void onActionKindChanged(PlatformActionKind actionKind) {
    _actionKind = actionKind;
    notifyListeners();
  }

  void onCupertinoColorSelected(Color? color) {
    _cupertinoColor = color;
    notifyListeners();
  }

  void onCupertinoForegroundColorSelected(Color? color) {
    _cupertinoForegroundColor = color;
    notifyListeners();
  }

  void onCupertinoPressedOpacityChanged(double value) {
    _cupertinoPressedOpacity = value;
    notifyListeners();
  }

  void onCupertinoSizeStyleSelected(CupertinoButtonSize size) {
    _cupertinoSizeStyle = size;
    notifyListeners();
  }
}
