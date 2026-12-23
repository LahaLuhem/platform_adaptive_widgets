import 'package:bdd_framework/bdd_framework.dart';
import 'package:checks/checks.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart' show PlatformBarAction;
import 'package:platform_adaptive_widgets/src/layout/internal/action_base.dart';

import '../../../support/awaited_input.dart';

void main() {
  const wasInKey = 'was in';
  const isInKey = 'is in';
  const runsKey = 'runs';

  // The input can change after the button is built and before it's rebuilt.
  Bdd(BddFeature('Action tap'))
      .scenario('A tap goes by the input at that moment')
      .given('the input was in when the button was built: <$wasInKey>')
      .and('it is in now: <$isInKey>')
      .when('the button is tapped')
      .then('it runs <$runsKey>')
      .example(val(wasInKey, false), val(isInKey, true), val(runsKey, pressed))
      .example(val(wasInKey, true), val(isInKey, false), val(runsKey, incomplete))
      .run((context) {
        final input = AwaitedInput(isIn: context.example.val(wasInKey) as bool);
        final action = PlatformBarAction(
          label: 'Save',
          requiredInput: input.requiredInput,
          onPressed: input.press,
        );
        final tap = tapFor(action, action.onPressed)!;

        input.isIn = context.example.val(isInKey) as bool;
        tap();

        check(input.taps).deepEquals([context.example.val(runsKey) as String]);
      });
}
