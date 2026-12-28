// Named after what they share, not after 1 of them.
// ignore_for_file: prefer-match-file-name

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import 'noop.dart';
import 'screen_reader.dart';

const apple = 'Apple';
const pear = 'Pear';
const plum = 'Plum';
const fruits = {apple, pear, plum};
const pickedFruit = apple;

/// Both select lists with [pickedFruit] picked, for what they share.
const Map<String, Widget Function({Set<String> options, bool isEnabled, String? header})>
selectLists = {'single select list': SingleFruitList.new, 'multi select list': MultiFruitList.new};

/// The [fruits] a screen reader hears as picked.
Iterable<String> fruitsReadAsPicked(WidgetTester tester) => fruits.where(
  (fruit) => readsAsPicked(tester.getSemantics(find.text(fruit)).getSemanticsData()),
);

class const SingleFruitList({
  final Set<String> options = fruits,
  final bool isEnabled = true,
  final String? header,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => PlatformSingleSelectList(
    options: options,
    selected: pickedFruit,
    label: (fruit) => fruit,
    onChanged: noopValue,
    isEnabled: isEnabled,
    header: header,
  );
}

class const MultiFruitList({
  final Set<String> options = fruits,
  final bool isEnabled = true,
  final String? header,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => PlatformMultiSelectList(
    options: options,
    selected: const {pickedFruit},
    label: (fruit) => fruit,
    onChanged: noopValue,
    isEnabled: isEnabled,
    header: header,
  );
}
