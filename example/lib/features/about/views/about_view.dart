import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';
import 'package:pmvvm/pmvvm.dart' show ProviderExtensions;

import '/app/app_view_model.dart';
import '/features/about/widgets/labeled_section.dart';
import '/features/core/data/models/app_args.dart';

/// The About tab: what the library is, a theme-mode control that dogfoods [PlatformSegmentButton], and
/// a readout of how this build is wired.
///
/// No view model of its own, since what it sets is the whole app's, in [AppViewModel].
class const AboutView({
  /// Only read to report the navigation mode.
  required final AppArgs args,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final appViewModel = context.fetch<AppViewModel>(listen: false);
    final primaryColor = PlatformTheme.of(context).primaryColor;

    return PlatformScaffold(
      appBarData: const PlatformAppBar(title: Text('About')),
      useSafeArea: true,
      body: ListView(
        padding: const .all(16),
        children: [
          Column(
            spacing: 8,
            children: [
              Icon(PlatformIcons.layers, size: 56, color: primaryColor),
              const Text(
                'platform_adaptive_widgets',
                textAlign: .center,
                style: TextStyle(fontSize: 20, fontWeight: .bold),
              ),
              const Text(
                'One widget tree. Cupertino on iOS and macOS, Material elsewhere, no app-code branching.',
                textAlign: .center,
              ),
            ],
          ),
          const Gap(32),
          LabeledSection(
            title: 'Appearance',
            child: ValueListenableBuilder(
              valueListenable: appViewModel.themeModeListenable,
              builder: (_, themeMode, _) => PlatformSegmentButton(
                choices: ThemeMode.values.toSet(),
                selectedChoice: themeMode,
                segmentBuilder: (mode) => Text(_themeModeLabel(mode)),
                onSelectionChanged: (mode) => appViewModel.onThemeModeSelected(mode!),
              ),
            ),
          ),
          const Gap(24),
          // Release builds only hold the device's own look.
          if (kDebugMode) ...[
            LabeledSection(
              title: 'Platform',
              child: Column(
                crossAxisAlignment: .start,
                spacing: 8,
                children: [
                  PlatformSegmentButton(
                    choices: const {TargetPlatform.android, TargetPlatform.iOS},
                    selectedChoice: defaultTargetPlatform,
                    segmentBuilder: (platform) => Text(platform.name),
                    onSelectionChanged: (platform) => appViewModel.onPlatformSelected(platform!),
                  ),
                  const Text('Preview the other platform without its device. Debug builds only.'),
                ],
              ),
            ),
            const Gap(24),
          ],
          LabeledSection(
            title: 'This build',
            child: Column(
              children: [
                PlatformListTile(
                  leading: Icon(PlatformIcons.branch),
                  title: const Text('Navigation'),
                  subtitle: Text(
                    args.isUsingGoRouter
                        ? 'go_router · StatefulShellRoute'
                        : 'Navigator · scaffold-managed tabs',
                  ),
                ),
                PlatformListTile(
                  leading: Icon(PlatformIcons.smartphone),
                  title: const Text('Rendering'),
                  subtitle: Text(_platformLabel),
                ),
              ],
            ),
          ),
          if (args.isUsingGoRouter) ...[
            const Gap(24),
            LabeledSection(
              title: 'Error screen',
              child: Column(
                crossAxisAlignment: .start,
                spacing: 8,
                children: [
                  PlatformButton(
                    // Deliberately unmatched: no RootTab case, so errorBuilder takes over.
                    onPressed: () => context.go('/no-such-route'),
                    emphasis: .medium,
                    child: const Text('Open a broken link'),
                  ),
                  const Text(
                    'Locations go_router cannot match render the adaptive not-found screen.',
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _themeModeLabel(ThemeMode mode) => switch (mode) {
    .system => 'System',
    .light => 'Light',
    .dark => 'Dark',
  };

  String get _platformLabel => switch (designLanguage) {
    .cupertino => 'Cupertino widgets',
    .material => 'Material widgets',
  };
}
