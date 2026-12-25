import 'package:cupertino_ui/cupertino_ui.dart' show OverlayVisibilityMode;
import 'package:flutter/widgets.dart';
import 'package:minted_contact/minted_contact.dart' show Email;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';
import 'package:pmvvm/pmvvm.dart';

/// State for the Text & search demos: their controllers, the live query and the playground's properties.
final class TextDemoViewModel() extends ViewModel {
  final searchController = TextEditingController();
  final textFieldController = TextEditingController();
  var _searchQuery = '';

  final accountFormKey = GlobalKey<FormState>();
  MaterialTextFieldVariant? _fieldVariant;
  var _formLabelPosition = PlatformLabelPosition.inside;
  var _isPinRevealed = false;

  final playgroundController = TextEditingController(text: 'Sample text');
  var _hintText = 'Placeholder';
  Color? _cursorColor;
  double _cursorWidth = 2;
  var _shouldObscure = false;
  var _textAlign = TextAlign.start;
  var _textFieldLabel = 'Label';
  var _textFieldLabelPosition = PlatformLabelPosition.inside;
  var _shouldFailCheck = false;
  var _textFieldStyle = CupertinoTextFieldStyle.bordered;
  var _clearButtonMode = OverlayVisibilityMode.editing;

  String get searchQuery => _searchQuery;

  MaterialTextFieldVariant? get fieldVariant => _fieldVariant;

  PlatformLabelPosition get formLabelPosition => _formLabelPosition;

  bool get isPinRevealed => _isPinRevealed;

  String get hintText => _hintText;

  Color? get cursorColor => _cursorColor;

  double get cursorWidth => _cursorWidth;

  bool get shouldObscure => _shouldObscure;

  TextAlign get textAlign => _textAlign;

  String get textFieldLabel => _textFieldLabel;

  /// An empty label has nothing to put outside the field, so it stays in.
  PlatformLabelPosition get textFieldLabelPosition =>
      _textFieldLabel.isEmpty ? .inside : _textFieldLabelPosition;

  bool get shouldFailCheck => _shouldFailCheck;

  CupertinoTextFieldStyle get textFieldStyle => _textFieldStyle;

  OverlayVisibilityMode get clearButtonMode => _clearButtonMode;

  String? validateEmail(String? email) =>
      Email.tryParse(email ?? '') != null ? null : 'Enter an email address';

  String? validatePassword(String? password) =>
      (password ?? '').length >= 8 ? null : 'Use at least 8 characters';

  void onSearchChanged(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> onTextSubmitted(String value) =>
      showPlatformToast(context: context, message: 'Submitted: $value');

  void onCheckAccountPressed() {
    accountFormKey.currentState?.validate();
  }

  void onFieldVariantSelected(MaterialTextFieldVariant? variant) {
    _fieldVariant = variant;
    notifyListeners();
  }

  void onFormLabelPositionSelected(PlatformLabelPosition position) {
    _formLabelPosition = position;
    notifyListeners();
  }

  void onPinRevealToggled() {
    _isPinRevealed = !_isPinRevealed;
    notifyListeners();
  }

  void onHintTextChanged(String value) {
    _hintText = value;
    notifyListeners();
  }

  void onCursorColorSelected(Color? color) {
    _cursorColor = color;
    notifyListeners();
  }

  void onCursorWidthChanged(double value) {
    _cursorWidth = value;
    notifyListeners();
  }

  void onObscureToggled({required bool value}) {
    _shouldObscure = value;
    notifyListeners();
  }

  void onTextAlignSelected(TextAlign align) {
    _textAlign = align;
    notifyListeners();
  }

  void onTextFieldLabelChanged(String value) {
    _textFieldLabel = value;
    notifyListeners();
  }

  void onTextFieldLabelPositionSelected(PlatformLabelPosition position) {
    _textFieldLabelPosition = position;
    notifyListeners();
  }

  void onFailCheckToggled({required bool value}) {
    _shouldFailCheck = value;
    notifyListeners();
  }

  void onTextFieldStyleSelected(CupertinoTextFieldStyle style) {
    _textFieldStyle = style;
    notifyListeners();
  }

  void onClearButtonModeSelected(OverlayVisibilityMode mode) {
    _clearButtonMode = mode;
    notifyListeners();
  }

  @override
  void dispose() {
    searchController.dispose();
    textFieldController.dispose();
    playgroundController.dispose();

    super.dispose();
  }
}
