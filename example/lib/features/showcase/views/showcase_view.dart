import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';
import 'package:pmvvm/pmvvm.dart';

import '/features/showcase/widgets/nuance_card.dart';
import 'showcase_view_model.dart';

/// A tour of the easy-to-get-wrong details the library handles, rather than a sample screen. Each card
/// names one and proves it live where it can.
class const ShowcaseView({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MVVM.builder(
    viewModel: ShowcaseViewModel(),
    viewBuilder: (context, viewModel) => PlatformScaffold(
      appBarData: const PlatformAppBar(title: Text('Under the hood')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const .all(16),
          child: Column(
            crossAxisAlignment: .stretch,
            spacing: 16,
            children: [
              NuanceCard(
                title: 'Tabs keep their state',
                body:
                    'Cupertino keeps its own tab index, while the go_router StatefulShell wants '
                    'to own it. PlatformTabScaffold keeps the 2 in sync, so switching tabs never '
                    'rebuilds a tab from scratch. Tap +, switch tabs and come back: the count is '
                    'still here.',
                demo: ValueListenableBuilder(
                  valueListenable: viewModel.tapCountListenable,
                  builder: (_, count, _) => Row(
                    spacing: 12,
                    children: [
                      PlatformButton(
                        onPressed: viewModel.onProbeIncremented,
                        emphasis: .medium,
                        child: const Text('Tap +'),
                      ),
                      Text('Count: $count'),
                    ],
                  ),
                ),
              ),
              NuanceCard(
                title: 'Native page transitions',
                body:
                    'The library adapts widgets, not routes, so the Navigator entry point ships a '
                    'thin pushPlatformRoute: a CupertinoPageRoute on Cupertino (swipe from the '
                    'left edge to go back), a MaterialPageRoute on Material.',
                code: 'pushPlatformRoute(context, (_) => const DetailPage())',
                demo: PlatformButton(
                  onPressed: () => viewModel.onPushPagePressed(large: false),
                  emphasis: .medium,
                  child: const Text('Push a page'),
                ),
              ),
              NuanceCard(
                title: 'Disable, never un-wire',
                body:
                    'PlatformSwitch and friends keep onChanged non-null and gate input with '
                    'isEnabled, since a null callback would mix up disabled and not yet wired. '
                    'Toggle the first switch to disable the second.',
                demo: Column(
                  crossAxisAlignment: .start,
                  spacing: 8,
                  children: [
                    ValueListenableBuilder(
                      valueListenable: viewModel.controlEnabledListenable,
                      builder: (_, enabled, _) => Row(
                        spacing: 12,
                        children: [
                          PlatformSwitch(
                            value: enabled,
                            onChanged: (value) => viewModel.onControlEnabledToggled(value: value),
                          ),
                          const Text('Enable the control below'),
                        ],
                      ),
                    ),
                    ValueListenableBuilder(
                      valueListenable: viewModel.controlEnabledListenable,
                      builder: (_, enabled, _) => ValueListenableBuilder(
                        valueListenable: viewModel.gatedValueListenable,
                        builder: (_, gatedValue, _) => Row(
                          spacing: 12,
                          children: [
                            PlatformSwitch(
                              value: gatedValue,
                              isEnabled: enabled,
                              onChanged: (value) => viewModel.onGatedToggled(value: value),
                            ),
                            const Text('Gated control'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              NuanceCard(
                title: 'Large titles, where they belong',
                body:
                    'Cupertino has a large navigation title that collapses on scroll, and '
                    'Material has no static equivalent. CupertinoNavigationBarData.large opts '
                    'in, and the same PlatformAppBar stays a standard bar on Material.',
                code: 'cupertinoNavigationBarData: CupertinoNavigationBarData(large: true)',
                demo: PlatformButton(
                  onPressed: () => viewModel.onPushPagePressed(large: true),
                  emphasis: .medium,
                  child: const Text('Push a large-title page'),
                ),
              ),
              const NuanceCard(
                title: 'One source of truth',
                body:
                    'Functional inputs (value, callbacks, controllers) live flat on the widget, '
                    'never inside a *Data class, so there is no widget.value versus data.value. '
                    'The per-platform *Data classes carry only the extras specific to each '
                    'platform.',
                code: 'PlatformSwitch(value: isOn, onChanged: onChanged)  // not data.value',
              ),
              const NuanceCard(
                title: 'Material-only capabilities, modelled honestly',
                body:
                    'Some things exist on one platform only, like a floating action button or a '
                    'unified app bar above a tab scaffold (the iOS HIG forbids both). Rather '
                    'than fake them everywhere, they live on the Material *Data class with no '
                    'Cupertino counterpart.',
                code: 'MaterialScaffoldData(floatingActionButton: fab)  // Cupertino has no FAB',
              ),
              const NuanceCard(
                title: 'heroTag collisions, handled',
                body:
                    '2 CupertinoNavigationBars on screen during a transition (a tab scaffold and '
                    'a pushed page) share a default hero tag and crash the animation. So do 2 '
                    'FABs. The library exposes heroTag, so each gets its own.',
                code: "CupertinoNavigationBarData(heroTag: 'profile')",
              ),
              const NuanceCard(
                title: 'Branch with a switch, not a helper',
                body:
                    'A switch on designLanguage drops the other look from release builds. '
                    'Anything handed both looks keeps it: values get built before the pick, and '
                    'the compiler counts closures as run even when nothing calls them.',
                code:
                    'switch (designLanguage) '
                    '{ .material => MaterialX(), .cupertino => CupertinoX() }',
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
