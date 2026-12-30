import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPage;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show AppBar, CircularProgressIndicator, FloatingActionButton, NavigationDestination;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

const _tab = TabDestination(inactiveIcon: SizedBox(), view: SizedBox());
const _viewlessTab = TabDestination(inactiveIcon: SizedBox());
const _fieldTabs = [
  TabDestination(
    inactiveIcon: SizedBox(),
    label: 'Tab 0',
    view: Center(child: PlatformTextField(label: 'Test TextField')),
  ),
  TabDestination(inactiveIcon: SizedBox(), label: 'Tab 1', view: SizedBox()),
];
const _longContent = SizedBox(height: 5000);
const _scrolledDown = 500.0;

/// The [_LongList] pushed over a tab. The tabs' own go by their index.
const _pushedList = 2;

void main() {
  final setup = BddFeature('PlatformTabScaffold setup');

  // Material's NavigationBar refuses it by itself.
  Bdd(setup).scenario('refuses a single tab').runWidgets((tester) async {
    await pumpPlatformWidget(tester, const PlatformTabScaffold(tabDestinations: [_tab]));

    check(tester.takeException()).isA<AssertionError>();
  }, variant: iosOnly);

  Bdd(setup)
      .scenario('refuses what leaves open who shows or switches the tabs')
      .runOutlineWidgets(
        examples: {
          'views and a tabBodyBuilder': PlatformTabScaffold(
            tabDestinations: List.filled(2, _tab),
            onTabDestinationTap: noopValue,
            tabBodyBuilder: (_, _) => const SizedBox(),
          ),
          'views and a tabBody': PlatformTabScaffold(
            tabDestinations: List.filled(2, _tab),
            onTabDestinationTap: noopValue,
            tabBody: const SizedBox(),
          ),
          'no body at all': PlatformTabScaffold(tabDestinations: List.filled(2, _viewlessTab)),
          'a tabBodyBuilder without an onTabDestinationTap': PlatformTabScaffold(
            tabDestinations: List.filled(2, _viewlessTab),
            tabBodyBuilder: (_, _) => const SizedBox(),
          ),
          'a selectedIndex past the last tab': PlatformTabScaffold(
            selectedIndex: 2,
            tabDestinations: List.filled(2, _tab),
          ),
        },
        outline: (tester, platformTabScaffold) async {
          await pumpPlatformWidget(tester, platformTabScaffold);

          check(tester.takeException()).isA<AssertionError>();
        },
        variant: androidOnly,
      );

  // Cupertino's BottomNavigationBarItem takes no key, so only Material has a widget to put it on.
  Bdd(setup).scenario("a tab's key reaches its Material destination").runWidgets((tester) async {
    const key = Key('second tab');
    await pumpPlatformWidget(
      tester,
      const PlatformTabScaffold(
        tabDestinations: [
          _tab,
          TabDestination(inactiveIcon: SizedBox(), view: SizedBox(), key: key),
        ],
      ),
    );

    check(tester.widget(find.byKey(key))).isA<NavigationDestination>();
  }, variant: androidOnly);

  final ownTabs = BddFeature('PlatformTabScaffold switches tabs by itself');

  Bdd(ownTabs).scenario('a tap opens its tab and tells the app').runWidgets((tester) async {
    final tappedIndexes = <int>[];
    await pumpPlatformWidget(
      tester,
      PlatformTabScaffold(tabDestinations: _tabs(2), onTabDestinationTap: tappedIndexes.add),
    );
    await _tapTab(tester, 1);

    check(find.text('Body 0').evaluate()).isEmpty;
    check(find.text('Body 1').evaluate()).isNotEmpty;
    check(_isPicked(tester, 1)).isTrue;
    check(tappedIndexes).deepEquals([1]);
  });

  Bdd(ownTabs).scenario('the last tab opens once the open one is gone').runWidgets((tester) async {
    await pumpPlatformWidget(tester, PlatformTabScaffold(tabDestinations: _tabs(3)));
    await _tapTab(tester, 2);
    await pumpPlatformWidget(tester, PlatformTabScaffold(tabDestinations: _tabs(2)));

    check(find.text('Body 1').evaluate()).isNotEmpty;
  }, variant: androidOnly);

  Bdd(ownTabs).scenario('restorationId brings the open tab back').runWidgets((tester) async {
    await _pumpRestorable(
      tester,
      PlatformTabScaffold(restorationId: 'tabs', tabDestinations: _tabs(2)),
    );
    await _tapTab(tester, 1);
    await tester.restartAndRestore();

    check(find.text('Body 1').evaluate()).isNotEmpty;
  }, variant: androidOnly);

  Bdd(ownTabs).scenario('an open tab shows its changed view').runWidgets((tester) async {
    for (final label in ['Before', 'After']) {
      await pumpPlatformWidget(
        tester,
        PlatformTabScaffold(tabDestinations: _tabs(2, viewBuilder: (_) => Text(label))),
      );
    }

    check(find.text('After').evaluate()).isNotEmpty;
  }, variant: iosOnly);

  Bdd(ownTabs).scenario('a tab fills the page').runWidgets((tester) async {
    await pumpPlatformWidget(tester, PlatformTabScaffold(tabDestinations: _tabs(2)));

    check(tester.getSize(find.text('Body 0')).width).equals(phoneSize.width);
  }, variant: androidOnly);

  final tabFocus = BddFeature("PlatformTabScaffold's focus");

  // Cupertino's opens it again, see "until upstream" below.
  Bdd(tabFocus)
      .scenario('coming back to a tab leaves the keyboard closed')
      .runWidgets((tester) async {
        await _pumpFieldInTab(tester);
        await _tapTab(tester, 1);
        await _tapTab(tester, 0);
        await pumpTransition(tester);

        check(tester.testTextInput.isVisible).isFalse;
      }, variant: androidOnly);

  // The HIG leaves an iOS bar to Full Keyboard Access, which doesn't use Flutter's focus.
  Bdd(tabFocus).scenario('the Tab key goes from a tab to the bar').runWidgets((tester) async {
    await pumpPlatformWidget(
      tester,
      PlatformTabScaffold(
        tabDestinations: _tabs(
          2,
          viewBuilder: (_) => const Focus(autofocus: true, child: SizedBox()),
        ),
      ),
    );
    await tester.pump();
    await pressKey(tester, .tab);

    check(
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<NavigationDestination>(),
    ).isNotNull();
  }, variant: androidOnly);

  // Only Material has a bar above the tabs.
  Bdd(tabFocus)
      .scenario('a field above the tabs keeps its focus while the app rebuilds')
      .runWidgets((tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        for (final label in ['Before', 'After']) {
          await pumpPlatformWidget(
            tester,
            PlatformTabScaffold(
              tabDestinations: _tabs(2, viewBuilder: (_) => Text(label)),
              materialTabScaffoldData: MaterialTabScaffoldData(
                appBar: AppBar(
                  title: Focus(focusNode: focusNode, child: const SizedBox()),
                ),
              ),
            ),
          );
          if (label == 'Before') focusNode.requestFocus();
          await tester.pump();
        }

        check(focusNode.hasFocus).isTrue;
      }, variant: androidOnly);

  // Only Cupertino gives each tab a navigator.
  final tabPages = BddFeature("PlatformTabScaffold's pages in a tab");

  Bdd(tabPages).scenario('stay while another tab is open').runWidgets((tester) async {
    await _pumpPushedPage(tester, const Text('Pushed'));
    await _tapTab(tester, 1);
    await _tapTab(tester, 0);
    await pumpTransition(tester);

    check(find.text('Pushed').evaluate()).isNotEmpty;
  }, variant: iosOnly);

  final openTabTap = BddFeature('A 2nd tap on the open tab');

  Bdd(openTabTap)
      .scenario('scrolls its page to the top, and no other')
      .runOutlineWidgets(
        examples: {
          'a view per tab': PlatformTabScaffold(
            tabDestinations: _tabs(2, viewBuilder: _LongList.new),
          ),
          'a tabBodyBuilder': const _ListTabs(),
          'a tabBody': const _ListTabs(hasTabBody: true),
        },
        outline: (tester, tabScaffold) async {
          await pumpPlatformWidget(tester, tabScaffold);
          _scrollDown(tester, 0);
          await _tapTab(tester, 1);
          _scrollDown(tester, 1);
          await _tapTab(tester, 1);
          await pumpTransition(tester);
          check(_position(tester, 1).pixels).equals(0);

          // Hidden, it wouldn't have moved yet.
          await _tapTab(tester, 0);
          await pumpTransition(tester);
          check(_position(tester, 0).pixels).equals(_scrolledDown);
        },
      );

  Bdd(openTabTap)
      .scenario('scrolls a list that brought its own controller')
      .runOutlineWidgets<Widget Function(ScrollController scrollController)>(
        examples: {
          'a ListView': (scrollController) =>
              ListView(controller: scrollController, children: const [_longContent]),
          'a SingleChildScrollView': (scrollController) =>
              SingleChildScrollView(controller: scrollController, child: _longContent),
        },
        outline: (tester, build) async {
          final scrollController = ScrollController(initialScrollOffset: _scrolledDown);
          addTearDown(scrollController.dispose);
          await pumpPlatformWidget(
            tester,
            PlatformTabScaffold(
              tabDestinations: _tabs(
                2,
                viewBuilder: (index) => index == 0 ? build(scrollController) : const SizedBox(),
              ),
            ),
          );
          await _tapTab(tester, 0);
          await pumpTransition(tester);

          check(scrollController.offset).equals(0);
        },
        variant: androidOnly,
      );

  Bdd(openTabTap)
      .scenario('jumps to the top for someone who asked for less motion')
      .runWidgets((tester) async {
        askForLessMotion(tester);
        await pumpPlatformWidget(
          tester,
          PlatformTabScaffold(tabDestinations: _tabs(2, viewBuilder: _LongList.new)),
        );
        _scrollDown(tester, 0);
        await _tapTab(tester, 0);

        check(_position(tester, 0).pixels).equals(0);
      }, variant: androidOnly);

  Bdd(openTabTap)
      .scenario('scrolls a pushed page on Material, and stays on it')
      .runWidgets((tester) async {
        await _pumpPushedList(tester, const _ListTabs(hasTabBody: true));
        await _tapTab(tester, 0);
        await pumpTransition(tester);

        check(_position(tester, _pushedList).pixels).equals(0);
        check(_position(tester, 0).pixels).equals(_scrolledDown);
      }, variant: androidOnly);

  Bdd(openTabTap)
      .scenario("goes back to the tab's 1st page on Cupertino, and leaves it where it was")
      .runOutlineWidgets(
        examples: {
          'a view per tab': PlatformTabScaffold(
            tabDestinations: _tabs(2, viewBuilder: _LongList.new),
          ),
          'a tabBody': const _ListTabs(hasTabBody: true),
        },
        outline: (tester, tabScaffold) async {
          await _pumpPushedList(tester, tabScaffold);
          await _tapTab(tester, 0);
          await pumpTransition(tester);

          check(find.byKey(const ValueKey(_pushedList)).evaluate()).isEmpty;
          check(_position(tester, 0).pixels).equals(_scrolledDown);
        },
        variant: iosOnly,
      );

  Bdd(openTabTap).scenario('goes back in no other tab').runWidgets((tester) async {
    await _pumpPushedList(tester, const _ListTabs(hasTabBody: true));
    await _tapTab(tester, 1);
    await _tapTab(tester, 1);
    await _tapTab(tester, 0);
    await pumpTransition(tester);

    check(find.byKey(const ValueKey(_pushedList)).evaluate()).isNotEmpty;
  }, variant: iosOnly);

  Bdd(openTabTap).scenario('leaves a page that refuses to close').runWidgets((tester) async {
    await _pumpPushedPage(tester, const PopScope(canPop: false, child: Text('Unsaved')));
    await _tapTab(tester, 0);
    await pumpTransition(tester);

    check(find.text('Unsaved').evaluate()).isNotEmpty;
  }, variant: iosOnly);

  Bdd(openTabTap).scenario('asks a page that answers later only once').runWidgets((tester) async {
    var askedCount = 0;
    await pumpPlatformWidget(
      tester,
      _AppSwitchedTabs(
        selectedIndex: 0,
        tabBody: Navigator(
          pages: const [
            CupertinoPage<void>(child: Text('Body 0')),
            CupertinoPage<void>(child: Text('Asks first')),
          ],
          // How go_router runs its `onExit`, which may open a dialog.
          // ignore: deprecated_member_use
          onPopPage: (_, _) {
            // Asked over and over, the app would hang.
            if (++askedCount > 1) throw StateError('Asked again');

            return false;
          },
        ),
      ),
    );
    await _tapTab(tester, 0);

    check(tester.takeException()).isNull;
    check(askedCount).equals(1);
  }, variant: iosOnly);

  // Or go_router's goBranch puts the old address back.
  Bdd(openTabTap).scenario('tells the app before it goes back').runWidgets((tester) async {
    bool? wasPushed;
    await _pumpPushedList(
      tester,
      _ListTabs(
        hasTabBody: true,
        onOpenTabTap: (navigatorState) => wasPushed = navigatorState.canPop(),
      ),
    );
    await _tapTab(tester, 0);

    check(wasPushed).isNotNull().isTrue;
  }, variant: iosOnly);

  final appTabs = BddFeature('PlatformTabScaffold follows the app');

  Bdd(appTabs)
      .scenario('a tap the app says no to changes nothing')
      .runOutlineWidgets(
        examples: {
          'a tabBodyBuilder': const _AppSwitchedTabs(selectedIndex: 0),
          'a tabBody': const _AppSwitchedTabs(selectedIndex: 0, tabBody: Text('Body 0')),
        },
        outline: (tester, appSwitchedTabs) async {
          await pumpPlatformWidget(tester, appSwitchedTabs);
          await _tapTab(tester, 1);

          check(find.text('Body 0').evaluate()).isNotEmpty;
          check(_isPicked(tester, 0)).isTrue;
        },
      );

  Bdd(appTabs)
      .scenario('a changed selectedIndex opens its tab')
      .runOutlineWidgets(
        examples: {
          'the scaffold switches tabs': (int selectedIndex) =>
              PlatformTabScaffold(selectedIndex: selectedIndex, tabDestinations: _tabs(2)),
          'the app switches tabs': (int selectedIndex) =>
              _AppSwitchedTabs(selectedIndex: selectedIndex),
        },
        outline: (tester, build) async {
          await pumpPlatformWidget(tester, build(0));
          await pumpPlatformWidget(tester, build(1));

          check(find.text('Body 1').evaluate()).isNotEmpty;
        },
      );

  Bdd(appTabs).scenario('a tabBody keeps its state from tab to tab').runWidgets((tester) async {
    var startCount = 0;
    final tabBody = _StartReporter(onStart: () => startCount++);
    await pumpPlatformWidget(tester, _AppSwitchedTabs(selectedIndex: 0, tabBody: tabBody));
    await pumpPlatformWidget(tester, _AppSwitchedTabs(selectedIndex: 1, tabBody: tabBody));

    check(find.byWidget(tabBody).evaluate()).isNotEmpty;
    check(startCount).equals(1);
  });

  Bdd(appTabs).scenario("the app's tab wins over a saved one").runWidgets((tester) async {
    var selectedIndex = 0;
    await _pumpRestorable(
      tester,
      StatefulBuilder(
        builder: (_, setState) => _AppSwitchedTabs(
          selectedIndex: selectedIndex,
          onTabDestinationTap: (index) => setState(() => selectedIndex = index),
        ),
      ),
    );
    await _tapTab(tester, 1);
    selectedIndex = 0;
    await tester.restartAndRestore();

    check(find.text('Body 0').evaluate()).isNotEmpty;
  }, variant: androidOnly);

  // Cupertino gets the same from CupertinoTabScaffold.
  final hiddenTabs = BddFeature("PlatformTabScaffold's hidden tabs on Material");

  Bdd(hiddenTabs).scenario('build on the 1st visit and stay').runWidgets((tester) async {
    final startedIndexes = <int>[];
    await pumpPlatformWidget(
      tester,
      PlatformTabScaffold(
        tabDestinations: _tabs(
          3,
          viewBuilder: (index) => _StartReporter(onStart: () => startedIndexes.add(index)),
        ),
      ),
    );
    check(startedIndexes).deepEquals([0]);

    await _tapTab(tester, 1);
    await _tapTab(tester, 0);
    check(startedIndexes).deepEquals([0, 1]);
  }, variant: androidOnly);

  Bdd(hiddenTabs).scenario('stop their animations').runWidgets((tester) async {
    await pumpPlatformWidget(
      tester,
      PlatformTabScaffold(
        tabDestinations: _tabs(
          2,
          viewBuilder: (index) => index == 0 ? const CircularProgressIndicator() : const SizedBox(),
        ),
      ),
    );
    check(tester.hasRunningAnimations).isTrue;

    await _tapTab(tester, 1);
    await pumpTransition(tester);
    check(tester.hasRunningAnimations).isFalse;
  }, variant: androidOnly);

  // 2 heroes with 1 tag on screen assert as a page opens.
  Bdd(hiddenTabs).scenario("keep their heroes out of a new page's way").runWidgets((tester) async {
    await pumpPlatformWidget(
      tester,
      PlatformTabScaffold(
        tabDestinations: _tabs(
          2,
          viewBuilder: (_) => const FloatingActionButton(onPressed: noop, child: SizedBox()),
        ),
      ),
    );
    await _tapTab(tester, 1);
    await _pushPage(tester, from: find.byType(FloatingActionButton), page: const SizedBox());

    check(tester.takeException()).isNull;
  }, variant: androidOnly);

  final untilUpstream = BddFeature('PlatformTabScaffold, until upstream');

  Bdd(untilUpstream).scenario('coming back to a tab opens the keyboard again').runWidgets((
    tester,
  ) async {
    await _pumpFieldInTab(tester);
    await _tapTab(tester, 1);
    await _tapTab(tester, 0);
    await pumpTransition(tester);

    check(
      because:
          'cupertino_ui may have fixed flutter/flutter#199509. Drop the known gap from the docs, '
          'and this scenario.',
      tester.testTextInput.isVisible,
    ).isTrue;
  }, variant: iosOnly);
}

List<TabDestination> _tabs(int tabCount, {Widget Function(int index)? viewBuilder}) => [
  for (var i = 0; i < tabCount; i++)
    TabDestination(
      inactiveIcon: const SizedBox(),
      label: 'Tab $i',
      view: viewBuilder == null ? Text('Body $i') : viewBuilder(i),
    ),
];

Future<void> _tapTab(WidgetTester tester, int index) async {
  await tester.tap(find.text('Tab $index'));
  await tester.pump();
}

bool _isPicked(WidgetTester tester, int index) =>
    tester.getSemantics(find.text('Tab $index')).flagsCollection.isSelected == .isTrue;

/// Focuses the field in [_fieldTabs].
Future<void> _pumpFieldInTab(WidgetTester tester) async {
  await pumpPlatformWidget(tester, const PlatformTabScaffold(tabDestinations: _fieldTabs));
  await tester.tap(find.byType(PlatformTextField));
  await tester.pump();
  check(tester.testTextInput.isVisible).isTrue;
}

/// Opens [page] in the 1st of 2 tabs.
Future<void> _pumpPushedPage(WidgetTester tester, Widget page) async {
  await pumpPlatformWidget(tester, PlatformTabScaffold(tabDestinations: _tabs(2)));
  await _pushPage(tester, from: find.text('Body 0'), page: page);
}

Future<void> _pushPage(WidgetTester tester, {required Finder from, required Widget page}) {
  Navigator.of(tester.element(from))
      .push(PageRouteBuilder<void>(pageBuilder: (_, _, _) => page))
      .ignore();

  return pumpTransition(tester);
}

void _scrollDown(WidgetTester tester, int index) => _position(tester, index).jumpTo(_scrolledDown);

/// Where the [_LongList] of [index] is, its tab hidden or not.
ScrollPosition _position(WidgetTester tester, int index) => tester
    .state<ScrollableState>(
      find.descendant(
        of: find.byKey(ValueKey(index), skipOffstage: false),
        matching: find.byType(Scrollable, skipOffstage: false),
        skipOffstage: false,
      ),
    )
    .position;

/// Opens a scrolled [_pushedList] over the scrolled 1st page of [tabScaffold].
Future<void> _pumpPushedList(WidgetTester tester, Widget tabScaffold) async {
  await pumpPlatformWidget(tester, tabScaffold);
  _scrollDown(tester, 0);
  await _pushPage(tester, from: find.byKey(const ValueKey(0)), page: const _LongList(_pushedList));
  _scrollDown(tester, _pushedList);
}

/// Pumps [home] in an app that saves its state, for [WidgetTester.restartAndRestore].
Future<void> _pumpRestorable(WidgetTester tester, Widget home) => tester.pumpWidget(
  RootRestorationScope(
    restorationId: 'root',
    child: PlatformApp(restorationScopeId: 'app', home: home),
  ),
);

/// 2 tabs the app switches, through its [tabBody] or else a `tabBodyBuilder`.
class const _AppSwitchedTabs({
  required final int selectedIndex,
  final ValueChanged<int> onTabDestinationTap = noopValue,
  final Widget? tabBody,
  final Widget Function(int index)? viewBuilder,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => PlatformTabScaffold(
    restorationId: 'tabs',
    selectedIndex: selectedIndex,
    tabDestinations: const [
      TabDestination(inactiveIcon: SizedBox(), label: 'Tab 0'),
      TabDestination(inactiveIcon: SizedBox(), label: 'Tab 1'),
    ],
    onTabDestinationTap: onTabDestinationTap,
    tabBody: tabBody,
    tabBodyBuilder: tabBody == null
        ? (_, index) => viewBuilder?.call(index) ?? Text('Body $index')
        : null,
  );
}

/// 2 tabs with a [_LongList] each, in an app that opens every tab you tap.
class const _ListTabs({
  /// A navigator per tab, as go_router's `.indexedStack` shell has it.
  final bool hasTabBody = false,
  final ValueChanged<NavigatorState>? onOpenTabTap,
}) extends StatefulWidget {
  @override
  State<_ListTabs> createState() => _ListTabsState();
}

class _ListTabsState() extends State<_ListTabs> {
  final _navigatorKeys = [GlobalKey<NavigatorState>(), GlobalKey<NavigatorState>()];
  var _selectedIndex = 0;

  @override
  Widget build(BuildContext context) => _AppSwitchedTabs(
    selectedIndex: _selectedIndex,
    onTabDestinationTap: (index) {
      if (index == _selectedIndex) {
        widget.onOpenTabTap?.call(_navigatorKeys[index].currentState!);
      }
      setState(() => _selectedIndex = index);
    },
    viewBuilder: _LongList.new,
    tabBody: widget.hasTabBody
        ? IndexedStack(
            index: _selectedIndex,
            children: [
              for (final (index, navigatorKey) in _navigatorKeys.indexed)
                Navigator(
                  key: navigatorKey,
                  onGenerateRoute: (_) =>
                      PageRouteBuilder<void>(pageBuilder: (_, _, _) => _LongList(index)),
                ),
            ],
          )
        : null,
  );
}

/// A list far longer than the screen, found by its [index].
class const _LongList(final int index) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      ListView(key: ValueKey(index), children: const [_longContent]);
}

class const _StartReporter({required final VoidCallback onStart}) extends StatefulWidget {
  @override
  State<_StartReporter> createState() => _StartReporterState();
}

class _StartReporterState() extends State<_StartReporter> {
  @override
  void initState() {
    super.initState();

    widget.onStart();
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}
