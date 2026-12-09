[![CI](https://github.com/LahaLuhem/platform_adaptive_widgets/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/LahaLuhem/platform_adaptive_widgets/actions/workflows/ci.yml)
[![Coverage Status](https://coveralls.io/repos/github/LahaLuhem/platform_adaptive_widgets/badge.svg?branch=master)](https://coveralls.io/github/LahaLuhem/platform_adaptive_widgets?branch=master)
[![Pub Version](https://img.shields.io/pub/v/platform_adaptive_widgets.svg)](https://pub.dev/packages/platform_adaptive_widgets)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](https://github.com/LahaLuhem/platform_adaptive_widgets/pulls)
[![Pub Points](https://img.shields.io/pub/points/platform_adaptive_widgets?logo=dart)](https://pub.dev/packages/platform_adaptive_widgets/score)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](./LICENSE)
[![GitHub issues](https://img.shields.io/github/issues/LahaLuhem/platform_adaptive_widgets.svg)](https://github.com/LahaLuhem/platform_adaptive_widgets/issues)
[![GitHub closed issues](https://img.shields.io/github/issues-closed/LahaLuhem/platform_adaptive_widgets.svg)](https://github.com/LahaLuhem/platform_adaptive_widgets/issues?q=is%3Aissue+is%3Aclosed)
[![GitHub pull requests](https://img.shields.io/github/issues-pr/LahaLuhem/platform_adaptive_widgets.svg)](https://github.com/LahaLuhem/platform_adaptive_widgets/pulls)
[![GitHub closed pull requests](https://img.shields.io/github/issues-pr-closed/LahaLuhem/platform_adaptive_widgets.svg)](https://github.com/LahaLuhem/platform_adaptive_widgets/pulls?q=is%3Apr+is%3Aclosed)

One set of widgets that feels native everywhere, **Cupertino** on iOS and macOS, **Material** on
everything else, without a single `Platform.isIOS` check in your own code.

You write `PlatformButton` once. Android users get a real Material button, iOS users get a real
`CupertinoButton`, and neither group feels like they wandered into the other platform's app. When a
platform genuinely needs special treatment, there's a typed knob for it, used only when you reach
for one.

<img src="https://raw.githubusercontent.com/LahaLuhem/platform_adaptive_widgets/master/doc/screenshots/property_editor.webp" width="480" alt="The live property editor on the same button, Material and Cupertino side by side">

|                                                                                         Material (Android)                                                                                         |                                                                                           Cupertino                                                                                            |
|:--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------:|:----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------:|
| <img src="https://raw.githubusercontent.com/LahaLuhem/platform_adaptive_widgets/master/doc/screenshots/material.png" width="240" alt="The actions menu as an M3 menu, Delete in the error colour"> | <img src="https://raw.githubusercontent.com/LahaLuhem/platform_adaptive_widgets/master/doc/screenshots/cupertino.png" width="240" alt="The same menu as a Cupertino pull-down, Delete in red"> |

<!-- TOC start (generated with https://github.com/derlin/bitdowntoc) -->

- [Why you'd want it](#why-youd-want-it)
- [How it compares](#how-it-compares)
- [Getting started](#getting-started)
- [See it live](#see-it-live)
- [Widget catalog](#widget-catalog)
  - [Dialogs](#dialogs)
  - [Interaction](#interaction)
  - [Layout](#layout)
  - [Painting](#painting)
    - [Generic Platform Widgets](#generic-platform-widgets)
    - [Platform Theme](#platform-theme)
    - [Platform value selectors](#platform-value-selectors)
    - [Other Extensions](#other-extensions)
    - [Models](#models)
- [Customizing per platform](#customizing-per-platform)
- [Compile-time platform pruning, verified](#compile-time-platform-pruning-verified)
- [Coming from flutter_platform_widgets?](#coming-from-flutter_platform_widgets)
- [Contributing](#contributing)
  - [Optional: AI-agent discovery symlinks](#optional-ai-agent-discovery-symlinks)
- [Contributors](#contributors)
- [Authors](#authors)
- [Used By](#used-by)

<!-- TOC end -->

---

## Why you'd want it

Flutter ships both Material and Cupertino widgets, but it leaves the choosing to you. So apps tend
to drift one of 2 ways: all-Material everywhere (which looks a little off on iOS), or a slowly
growing tangle of `if (Platform.isIOS)` branches you'll be maintaining for years.

This package makes that call for you, one widget at a time. Each `PlatformXxx` checks the platform
and builds the right native widget underneath, so your tree stays readable and the branching lives
in one tested place instead of sprinkled across the codebase.

It also picks by the job, not just the look. Asking before a delete, offering a few choices or
picking from a list each get the component that platform's guidelines name for it, and the package
handles the details they ask for: where Cancel goes, a destructive action turning red, a confirm
before it runs.

2 things it goes out of its way to avoid:

- **Lock-in.** The shared parts (your callbacks, values, controllers) sit right on the widget.
  Anything platform-specific goes in optional `MaterialXxxData` / `CupertinoXxxData` records you can
  happily ignore until you actually want to tweak one side.
- **Dead weight.** Release builds leave behind the platform you're not on: no Cupertino code tags
  along on Android, no Material code on iOS. And that isn't wishful thinking. CI
  [checks it on every PR](#compile-time-platform-pruning-verified).

```dart
// The usual way: branch by hand, and remember to do it everywhere.
Widget build(BuildContext context) {
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    return CupertinoButton.filled(onPressed: _save, child: const Text('Save'));
  }
  return FilledButton(onPressed: _save, child: const Text('Save'));
}

// With this package: one widget, the right look on each platform.
PlatformButton(onPressed: _save, emphasis: .high, child: const Text('Save'));
```

---

## How it compares

Flutter ships Material *and* Cupertino but won't pick between them for you, and the packages that
fill that gap fall into 2 camps. **Pure-Dart dispatch** renders Flutter's own Material/Cupertino
widgets per platform. **Native bridging** embeds real platform UI through platform views and method
channels. This package is firmly pure-Dart.

The trade is architectural rather than better-or-worse. Bridging gets you pixel-authentic native
chrome that Flutter's Cupertino widgets can't reproduce, and pays for it with platform-view
compositing, channel round-trips, an OS-version gate, native setup, and a dependency that can't be
tree-shaken. This package takes the other side: Flutter's Cupertino rather than real UIKit, no
channels, no native setup, and the unused platform pruned out of your binary.

Want the latest *native* iOS chrome? Go native. Want a light, no-bridge, prunable adaptive layer
across a broad widget set? That's this. For who's active in either camp right now, search
[pub.dev](https://pub.dev/packages?q=platform+adaptive).

---

## Getting started

```sh
flutter pub add platform_adaptive_widgets
```

Wrap your app in a `PlatformApp` and start using `PlatformXxx` widgets anywhere you'd normally reach
for a Material or Cupertino one:

```dart
import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => PlatformApp(
    title: 'Adaptive Demo',
    home: PlatformScaffold(
      appBarData: const PlatformAppBar(title: Text('Adaptive Demo')),
      body: Center(
        child: PlatformButton(
          onPressed: () {},
          emphasis: .high,
          child: const Text('Tap me'),
        ),
      ),
    ),
  );
}
```

Run that on an Android phone, and it's Material from top to bottom. Run the exact same code on an
iPhone and it's Cupertino. That's the whole trick.

> **Heads up:** iOS and macOS get Cupertino, every other platform gets Material, and on the web it
> goes by the browser's OS. [`APPENDIX.md`](./APPENDIX.md#android-ios-only) has the reasoning.

---

## See it live

Honestly, the quickest way to get a feel for it is to play with it. The [`example/`](./example) app
is a little interactive catalog: every widget gets its own card, and most come with a built-in
**property editor** so you can flip `isEnabled`, drag a slider, or pick a color and watch the widget
react right there on the device. There's also an **About** tab that swaps the rendered platform and
theme on the fly, which makes it easy to hold Material and Cupertino up next to each other without
ever rebuilding.

```sh
cd example
flutter run
```

It comes with 2 entry points, depending on how you like to route:
[`lib/main.dart`](./example/lib/main.dart) for plain navigator routing, and
[`lib/main_go_router.dart`](./example/lib/main_go_router.dart) for the declarative router.

---

## Widget catalog

Here's everything in the box. Each widget renders the native counterpart listed, and the `*Data`
column shows what you can pass to tune each side. See
[Customizing per platform](#customizing-per-platform) for how those work.

### Dialogs

| Widget / Function                                   | Material                                                                                    | Cupertino                                                                                                   | Data Classes                                              |
|-----------------------------------------------------|---------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------|
| `showPlatformDatePicker()`                          | `showDatePicker`                                                                            | `CupertinoDatePicker` + `showCupertinoModalPopup`                                                           | `MaterialDatePickerData`, `CupertinoDatePickerData`       |
| `showPlatformTimePicker()`                          | `showTimePicker`                                                                            | `CupertinoDatePicker` (time mode) + `showCupertinoModalPopup`                                               | `MaterialTimePickerData`, `CupertinoDatePickerData`       |
| `PlatformMenuPicker<T>`                             | `DropdownMenu` + `DropdownMenuEntry`                                                        | `CupertinoMenuAnchor` (≤5 items), `CupertinoPicker` in a popup (≤250) or a `CupertinoPageRoute` list (>250) | `MaterialMenuPickerData`, `CupertinoMenuPickerData`       |
| `PlatformActionsMenu` + `PlatformMenuAction`        | `MenuAnchor`, icons first, delete and discard in the error colour and confirmed in a dialog | `CupertinoMenuAnchor`, icons last, delete and discard in red and confirmed in an action sheet               | N/A                                                       |
| `showPlatformSheet<T>()` + `PlatformUnsavedChanges` | `showModalBottomSheet`, sized to its content                                                | `showCupertinoSheet` + `CupertinoPageScaffold`                                                              | N/A                                                       |
| `showPlatformFullscreenDialog<T>()`                 | `showDialog` + `Dialog.fullscreen` + `Scaffold`                                             | `CupertinoPageRoute` (`fullscreenDialog: true`) + `CupertinoPageScaffold`                                   | `MaterialFullscreenDialogData`                            |
| `showPlatformConfirm()` + `PlatformActionKind`      | `AlertDialog`, Cancel + a confirming action styled by `actionKind`                          | `CupertinoAlertDialog`, Cancel + a confirming action styled by `actionKind`                                 | `MaterialAlertDialogData`, `CupertinoAlertDialogData`     |
| `showPlatformRawDialog<T>()`                        | `showDialog` (no surface wrap)                                                              | `showCupertinoDialog` (no surface wrap)                                                                     | N/A (caller owns the surface)                             |
| `showPlatformRawModalBottomSheet<T>()`              | `showModalBottomSheet` (native Material)                                                    | smooth_sheets' `showModalSheet` + `Sheet`, sized to the content (no surface wrap)                           | `MaterialModalBottomSheetData`                            |
| `showPlatformChoices<T>()` + `PlatformChoice`       | `showModalBottomSheet`, a `ListTile` per choice, delete and discard in the error colour     | `CupertinoActionSheet`, delete and discard on top in red, Cancel added                                      | `MaterialModalBottomSheetData`, `CupertinoModalPopupData` |
| `showPlatformToast()` + `PlatformToastAction`       | `SnackBar` + `SnackBarAction` via `ScaffoldMessenger`                                       | A banner the package draws, since iOS has no toast. Prefer showing the change itself there                  | `MaterialToastData`, `CupertinoToastData`                 |
| `showPlatformAcknowledge()`                         | `AlertDialog` + single OK action                                                            | `CupertinoAlertDialog` + single OK action                                                                   | `MaterialAlertDialogData`, `CupertinoAlertDialogData`     |

### Interaction

| Widget                                      | Material                                                                                                                                                                                                                                                    | Cupertino                                                                                                                                                                                                                    | Data Classes                                              |
|---------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------|
| `PlatformButton` + `PlatformButtonEmphasis` | `FilledButton`, `FilledButton.tonal`, `OutlinedButton` or `TextButton` by `emphasis`, the error colours for a delete or discard, through their `.icon` factories for `PlatformButton.icon`, and `IconButton`'s matching style for `PlatformButton.iconOnly` | `CupertinoButton.filled`, `.tinted`, `.tinted` in `systemGrey` or plain by `emphasis`, red for a delete or discard. `PlatformButton.icon` puts the icon and label in a `Row`, `PlatformButton.iconOnly` holds the icon alone | `MaterialButtonData`, `CupertinoButtonData`               |
| `PlatformCloseButton`                       | `CloseButton`                                                                                                                                                                                                                                               | A round `CupertinoButton` with `CupertinoIcons.xmark`, drawn like UIKit's iOS 18 close button                                                                                                                                | N/A (flat params, no data classes)                        |
| `PlatformExpansionTile`                     | `ExpansionTile`                                                                                                                                                                                                                                             | `CupertinoExpansionTile`                                                                                                                                                                                                     | `MaterialExpansionTileData`, `CupertinoExpansionTileData` |
| `PlatformFormSection`                       | Rows under a `titleSmall` header in the primary colour, as Android's settings groups have it, and a `bodyMedium` footer                                                                                                                                     | `CupertinoFormSection.insetGrouped`                                                                                                                                                                                          | N/A (flat params, no data classes)                        |
| `PlatformMultiSelectList<T>`                | `CheckboxListTile`s, the box leading                                                                                                                                                                                                                        | `CupertinoListTile`s with a trailing checkmark in a `CupertinoListSection.insetGrouped`                                                                                                                                      | N/A (flat params, no data classes)                        |
| `PlatformScrollbar`                         | `Scrollbar`                                                                                                                                                                                                                                                 | `CupertinoScrollbar`                                                                                                                                                                                                         | `MaterialScrollbarData`, `CupertinoScrollbarData`         |
| `PlatformSearchBar`                         | `SearchBar`                                                                                                                                                                                                                                                 | `CupertinoSearchTextField`                                                                                                                                                                                                   | `MaterialSearchBarData`, `CupertinoSearchBarData`         |
| `PlatformSegmentButton<T>`                  | `SegmentedButton` + `ButtonSegment`                                                                                                                                                                                                                         | `CupertinoSlidingSegmentedControl`                                                                                                                                                                                           | `MaterialSegmentButtonData`, `CupertinoSegmentButtonData` |
| `PlatformSingleSelectList<T>`               | `RadioListTile`s in a `RadioGroup`                                                                                                                                                                                                                          | `CupertinoListTile`s with a trailing checkmark in a `CupertinoListSection.insetGrouped`                                                                                                                                      | N/A (flat params, no data classes)                        |
| `PlatformSlider`                            | `Slider`                                                                                                                                                                                                                                                    | `CupertinoSlider`                                                                                                                                                                                                            | `MaterialSliderData`, `CupertinoSliderData`               |
| `PlatformSwitch`                            | `Switch`                                                                                                                                                                                                                                                    | `CupertinoSwitch`                                                                                                                                                                                                            | `MaterialSwitchData`, `CupertinoSwitchData`               |
| `PlatformTextField`                         | `TextField`                                                                                                                                                                                                                                                 | `CupertinoTextField`                                                                                                                                                                                                         | `MaterialTextFieldData`, `CupertinoTextFieldData`         |

### Layout

| Widget                                 | Material                                                                                                                                                            | Cupertino                                                                                                                                                               | Data Classes                                                                |
|----------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------|
| `PlatformApp` / `PlatformApp.router`   | `MaterialApp` / `MaterialApp.router`                                                                                                                                | `CupertinoApp` / `CupertinoApp.router`                                                                                                                                  | `MaterialAppData`, `CupertinoAppData` (shared config is flat on the widget) |
| `PlatformAppBar` + `PlatformBarAction` | `AppBar`, each action an `IconButton` with its label as the tooltip, or a `TextButton`. A `.debounced` one shows a `CircularProgressIndicator` while slow work runs | `CupertinoNavigationBar`, each action a flush `CupertinoButton`, the primary one semibold. A `.debounced` one shows a `CupertinoActivityIndicator` while slow work runs | `MaterialAppBarData`, `CupertinoNavigationBarData`                          |
| `PlatformScaffold`                     | `Scaffold`                                                                                                                                                          | `CupertinoPageScaffold`                                                                                                                                                 | `MaterialScaffoldData`, `CupertinoScaffoldData`                             |
| `PlatformTabScaffold`                  | `Scaffold` + `NavigationBar` + `NavigationDestination`                                                                                                              | `CupertinoTabScaffold` + `CupertinoTabBar` + `CupertinoTabView`                                                                                                         | `MaterialTabScaffoldData`, `TabDestination`                                 |

### Painting

| Widget                      | Material                    | Cupertino                                         | Data Classes                                                      |
|-----------------------------|-----------------------------|---------------------------------------------------|-------------------------------------------------------------------|
| `PlatformListTile`          | `ListTile`                  | `CupertinoListTile` / `CupertinoListTile.notched` | `MaterialListTileData`, `CupertinoListTileData`                   |
| `PlatformProgressBar`       | `LinearProgressIndicator`   | `CupertinoLinearActivityIndicator`                | `MaterialProgressBarData`, `CupertinoProgressBarData`             |
| `PlatformProgressIndicator` | `CircularProgressIndicator` | `CupertinoActivityIndicator`                      | `MaterialProgressIndicatorData`, `CupertinoProgressIndicatorData` |

<details>
<summary><b>Utilities</b>: generic platform widgets, theme access, value selectors, extensions, and models</summary>

#### Generic Platform Widgets

Extend `PlatformWidgetBase` for a widget of your own, or switch on `designLanguage` for a one-off
([how](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/design_language.md)).
The 2 builder widgets keep the other look in release builds, so they're deprecated:

| Widget                  | Description                                                                                                    |
|-------------------------|----------------------------------------------------------------------------------------------------------------|
| `PlatformWidgetBase`    | Fill in `buildMaterial` and `buildCupertino`, and release builds keep only the look they show.                 |
| `PlatformWidget`        | Deprecated. Takes `materialBuilder` and `cupertinoBuilder` callbacks to render any custom widget per platform. |
| `PlatformWidgetBuilder` | Deprecated. Same as `PlatformWidget` but also passes a shared `child` widget to both builders.                 |

#### Platform Theme

`PlatformTheme.of(context)`: provides unified access to theme properties across platforms:

| Property                  | Material                                        | Cupertino                                            |
|---------------------------|-------------------------------------------------|------------------------------------------------------|
| `barBackgroundColor`      | `Theme.of(context).appBarTheme.backgroundColor` | `CupertinoTheme.of(context).barBackgroundColor`      |
| `primaryColor`            | `Theme.of(context).primaryColor`                | `CupertinoTheme.of(context).primaryColor`            |
| `primaryContrastingColor` | `Theme.of(context).colorScheme.onPrimary`       | `CupertinoTheme.of(context).primaryContrastingColor` |
| `scaffoldBackgroundColor` | `Theme.of(context).scaffoldBackgroundColor`     | `CupertinoTheme.of(context).scaffoldBackgroundColor` |
| `selectionHandleColor`    | `Theme.of(context).colorScheme.onSurface`       | `CupertinoTheme.of(context).selectionHandleColor`    |

#### Platform value selectors

Switch on `designLanguage`, one look per case, or read `isMaterial` / `isCupertino` right in an
`if`, and release builds drop the other look
([how](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/design_language.md)).
The value selectors keep it instead
([measured](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/costs.md#both-looks-in-one-call)),
so they're deprecated:

| Helper                                            | Description                                                              |
|---------------------------------------------------|--------------------------------------------------------------------------|
| `designLanguage`                                  | Which look the widgets use. Switch on it to match them.                  |
| `isMaterial`, `isCupertino`                       | Whether the widgets draw that look, for something only it gets.          |
| `platformValue<T>(material:, cupertino:)`         | Deprecated. Returns the value matching the current platform.             |
| `platformValueNullable<T>(material:, cupertino:)` | Deprecated. Nullable variant of `platformValue`.                         |
| `platformLazyValue<T>(material:, cupertino:)`     | Deprecated. Lazily evaluates only the callback for the current platform. |
| `platformLazyNullable<T>(material:, cupertino:)`  | Deprecated. Nullable variant of `platformLazyValue`.                     |
| `platformIcon(material:, cupertino:)`             | `BuildContext` extension for platform-specific `IconData`.               |

#### Other Extensions

| Extension                          | Description                        |
|------------------------------------|------------------------------------|
| `TimeOfDayExtensions.toDateTime()` | Converts `TimeOfDay` → `DateTime`. |

#### Models

| Model                      | Description                                                                                                                                                                                              |
|----------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `Date`, `Month`, `Weekday` | Calendar value types taken by `showPlatformDatePicker`. Re-exported from [`minted_chronology`](https://pub.dev/packages/minted_chronology), which refuses impossible dates instead of rolling them over. |
| `PlatformAdaptiveIcons`    | A class that provides adaptive icons based on the current platform.                                                                                                                                      |

</details>

---

## Customizing per platform

The mental model is short. Whatever both platforms share, your callbacks, values, controllers, plus
the odd visual that genuinely means the same thing on each side (a tint color, say), lives right on
the widget, so there's one source of truth and nothing to keep in sync. Whatever is truly
platform-specific lives in optional typed records: hand a `MaterialXxxData` to the Material branch,
a `CupertinoXxxData` to the Cupertino one. For most widgets, most of the time, you'll touch neither,
they're there for the moments you want one platform to behave a little differently.

```dart
PlatformButton.icon(
  onPressed: _add,
  emphasis: .high, // FilledButton.icon on Material, CupertinoButton.filled on Cupertino
  icon: const Icon(Icons.add),
  label: const Text('Add'),
  cupertinoButtonData: const CupertinoButtonData(pressedOpacity: 0.6), // Cupertino-only tuning
)
```

If you're ever unsure where a given property belongs,
[`APPENDIX.md`](./APPENDIX.md#field-classification) spells out the rule the package follows.

---

## Compile-time platform pruning, verified

This is the part people tend not to believe at first: the platform you're not on actually disappears
from your release build. Under AOT, `designLanguage` is a compile-time constant, so on Android the
Cupertino branches are dead code that the compiler tree-shakes away, and the same in reverse on iOS.

Since "trust me" is a weak engineering argument, 2 CI checks keep it honest on every PR:

- a **static AST guard**
  ([`test/guards/aot_pruning.dart`](./test/guards/aot_pruning.dart)) that fails
  the build if anyone reintroduces the closure-style dispatch that quietly defeats pruning, and
- a **real size benchmark** ([`tool/check_size_regression.dart`](./tool/check_size_regression.dart))
  that builds an app for Android and iOS with `--analyze-size`, and trips if either keeps more of
  the other look than a calibrated budget allows.

Want the full mechanism and the actual byte counts? They're in
[`APPENDIX.md#aot-pruning-rules`](./APPENDIX.md#aot-pruning-rules). Branching on the look in your
own code?
[`doc/design_language.md`](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/design_language.md)
shows the shapes that keep it pruned.

---

## Coming from flutter_platform_widgets?

You'll feel right at home. This package is a spiritual continuation of
[flutter_platform_widgets](https://pub.dev/packages/flutter_platform_widgets), and the `PlatformXxx`
naming carries straight over. The biggest change is that some jobs have their own entry point
instead of a generic dialog or sheet: `showPlatformConfirm`, `showPlatformChoices`,
`PlatformActionsMenu`. Per-platform tweaks go through typed `MaterialXxxData` / `CupertinoXxxData`
records (see [Customizing per platform](#customizing-per-platform)), the scope is intentionally
Material and Cupertino only, and the AOT-pruning promise is checked by CI rather than taken on
faith. Skim the [widget catalog](#widget-catalog) to find the equivalent of whatever you're using
today.

---

## Contributing

Issues and PRs welcome at <https://github.com/LahaLuhem/platform_adaptive_widgets>. Before sending a
non-trivial change, read [`CODESTYLE.md`](./CODESTYLE.md) for the house style,
[`.ai/AGENTS.md`](./.ai/AGENTS.md) for the hard rules and contributor / AI-agent guidelines, and
[`APPENDIX.md`](./APPENDIX.md) for the design rationale.

### Optional: AI-agent discovery symlinks

The canonical text for `AGENTS.md` and `CLAUDE.md` lives under `.ai/`. The repo root holds
**gitignored symlinks** (`AGENTS.md → .ai/AGENTS.md`, `CLAUDE.md → .ai/CLAUDE.md`,
`example/AGENTS.md → example/.ai/AGENTS.md`) so coding agents that auto-discover root-level guidance
files (Claude Code, Codex, Cursor, Copilot, …) find them without polluting the file tree with 2
extra Markdown files at each level. The arrangement is opt-in per contributor:

- **If you use a coding agent**, set the symlinks up once from the repo root:

  ```bash
  ln -s .ai/AGENTS.md AGENTS.md
  ln -s .ai/CLAUDE.md CLAUDE.md
  ln -s .ai/AGENTS.md example/AGENTS.md
  ```

- **If you don't use one**, skip the step entirely. The canonical files under `.ai/` are committed.
  Nothing in the build, lint, or test pipeline depends on the symlinks existing.
- **If you want different agent guidance for your own workflow**, drop a real `AGENTS.md` or
  `CLAUDE.md` at the repo root. A real file beats the symlink convention, your agent reads the root
  file you put there instead of the canonical one under `.ai/`. The committed `.ai/` copies remain
  the project default for everyone else.

The `CODESTYLE.md` files are not symlinked, they sit directly at the repo root and at `example/`,
since style serves humans and agents alike and is not AI-specific. See
[`APPENDIX.md`](./APPENDIX.md#ai-files-symlinked) for the rationale behind the `.ai/` arrangement.

## Contributors

<a href="https://github.com/LahaLuhem/platform_adaptive_widgets/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=LahaLuhem/platform_adaptive_widgets" alt="Contributors"/>
</a>

Made with [contrib.rocks](https://contrib.rocks).

## Authors

- [@LahaLuhem](https://www.github.com/LahaLuhem)

## Used By

This project is used by the following companies:

- Didata Automatisering B.V
- Dimerce B.V
</content>
</invoke>
