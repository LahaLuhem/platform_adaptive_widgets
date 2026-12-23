import 'package:bdd_framework/bdd_framework.dart';
import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart'
    show FakeAccessibilityFeatures, TestWidgetsFlutterBinding, addTearDown;
import 'package:platform_adaptive_widgets/src/utils/internal/less_motion.dart';

void main() {
  final platformDispatcher = TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;

  const settingKey = 'setting';
  const asksKey = 'asks';
  const removeAnimations = "Android's Remove animations";
  const reduceMotion = "iOS's Reduce Motion";
  const nothing = 'nothing';
  const featuresOf = {
    removeAnimations: FakeAccessibilityFeatures(disableAnimations: true),
    reduceMotion: FakeAccessibilityFeatures(reduceMotion: true),
    nothing: FakeAccessibilityFeatures(),
  };

  Bdd(BddFeature('Less motion'))
      .scenario("Either platform's setting asks for less motion")
      .given('the device has <$settingKey> turned on')
      .when('an animation starts')
      .then('it is asked to move less: <$asksKey>')
      .example(val(settingKey, removeAnimations), val(asksKey, true))
      .example(val(settingKey, reduceMotion), val(asksKey, true))
      .example(val(settingKey, nothing), val(asksKey, false))
      .run((context) {
        platformDispatcher.accessibilityFeaturesTestValue =
            featuresOf[context.example.val(settingKey) as String]!;
        addTearDown(platformDispatcher.clearAccessibilityFeaturesTestValue);

        check(asksForLessMotion).equals(context.example.val(asksKey) as bool);
      });
}
