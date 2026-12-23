import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show LoadingIndicator;

import '/src/foundation/platform_widget_base.dart';

/// How long a wait lasts before anything shows it: M3's line for a short wait
/// ([M3 loading indicator](https://m3.material.io/components/loading-indicator/guidelines)). The HIG gives
/// none.
@internal
const kShortWaitDelay = Duration(milliseconds: 200);

/// Each look's spinner for a short wait. iOS has the one for every wait.
@internal
class const ShortWaitSpinner({final Color? color, super.key}) extends PlatformWidgetBase {
  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) => LoadingIndicator(color: color);

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) => CupertinoActivityIndicator(color: color);
}
