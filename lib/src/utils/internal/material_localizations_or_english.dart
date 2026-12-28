import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show DefaultMaterialLocalizations, MaterialLocalizations;

/// Material's words, for what cupertino_ui lacks, like OK and Close
/// ([flutter/packages#13589](https://github.com/flutter/packages/pull/13589)). English on iOS in an app
/// without Material's translations.
@internal
MaterialLocalizations materialLocalizationsOrEnglish(BuildContext context) =>
    Localizations.of<MaterialLocalizations>(context, MaterialLocalizations) ??
    const DefaultMaterialLocalizations();
