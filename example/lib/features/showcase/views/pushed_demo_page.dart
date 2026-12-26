import 'package:flutter/widgets.dart';
import 'package:gap/gap.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

/// Somewhere to push to, for the page-transition and large-title proofs in the Under-the-hood tab.
///
/// Arrives on a `CupertinoPageRoute` on Cupertino, so it swipes back, and a `MaterialPageRoute` on Material.
class const PushedDemoPage({
  /// Opts into Cupertino's large, collapse-on-scroll title. Material has no such bar and ignores it.
  required final bool shouldUseLargeTitle,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => PlatformScaffold(
    appBarData: PlatformAppBar(
      title: const Text('Pushed page'),
      cupertinoNavigationBarData: CupertinoNavigationBarData(large: shouldUseLargeTitle),
    ),
    useSafeArea: true,
    body: ListView(
      padding: const .all(16),
      children: [
        Text(
          shouldUseLargeTitle
              ? 'This nav bar sets large: true. On Cupertino the title is large and '
                    'collapses as you scroll. On Material the same PlatformAppBar '
                    'is a standard bar.'
              : 'Pushed with pushPlatformRoute, a CupertinoPageRoute on Cupertino '
                    '(swipe from the left edge to go back), a MaterialPageRoute '
                    'on Material.',
        ),
        const Gap(16),
        for (var line = 1; line <= 20; line++)
          Padding(padding: const .symmetric(vertical: 8), child: Text('Scrollable line $line')),
      ],
    ),
  );
}
