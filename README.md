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

Widgets that feel native everywhere, **Cupertino** on iOS and macOS, **Material** on everything
else, with no `Platform.isIOS` in your code.

Write `PlatformButton` once. Android gets a real Material button, iOS a real `CupertinoButton`.
Where one platform needs something special, there's a typed setting for it.

<img src="https://raw.githubusercontent.com/LahaLuhem/platform_adaptive_widgets/master/doc/screenshots/property_editor.webp" width="480" alt="The live property editor on the same button, Material and Cupertino side by side">

|                                                                                         Material (Android)                                                                                         |                                                                                           Cupertino                                                                                            |
|:--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------:|:----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------:|
| <img src="https://raw.githubusercontent.com/LahaLuhem/platform_adaptive_widgets/master/doc/screenshots/material.png" width="240" alt="The actions menu as an M3 menu, Delete in the error colour"> | <img src="https://raw.githubusercontent.com/LahaLuhem/platform_adaptive_widgets/master/doc/screenshots/cupertino.png" width="240" alt="The same menu as a Cupertino pull-down, Delete in red"> |

<!-- toc -->
- [Why you'd want it](#why-youd-want-it)
- [How it compares](#how-it-compares)
- [Getting started](#getting-started)
- [See it live](#see-it-live)
- [Widget catalog](#widget-catalog)
  - [Dialogs](#dialogs)
  - [Interaction](#interaction)
  - [Layout](#layout)
  - [Painting](#painting)
    - [Icons](#icons)
  - [Where an action goes](#where-an-action-goes)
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
<!-- tocstop -->

---

## Why you'd want it

It closes the gap between what M3 and Apple's HIG ask for and what Flutter's SDK gives you today, so
your app doesn't have to.

Flutter ships Material and Cupertino but leaves the choice to you, so apps end up all-Material (a
bit off on iOS) or full of `if (Platform.isIOS)` branches. Each `PlatformXxx` makes that call and
builds the native widget, so the branching lives in one tested place.

It picks by the job too. Confirming a delete, offering choices or picking from a list each get the
component the platform's guidelines name, with the details they ask for: where Cancel goes, a red
destructive action, a confirm before it runs.

It avoids 2 things:

- **Lock-in.** Callbacks, values and controllers sit on the widget. Platform tweaks go in optional
  `MaterialXxxData` / `CupertinoXxxData` records.
- **Dead weight.** Release builds drop the other platform's code, and CI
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

Packages for this come in 2 kinds. **Pure-Dart dispatch** renders Flutter's own Material and
Cupertino widgets per platform. **Native bridging** embeds real platform UI through platform views
and method channels. This package is pure Dart.

Bridging is pixel-exact. The price is native setup, a minimum OS version, calls back and forth to
native code, and a dependency your release build can't drop. This package draws Flutter's own
Cupertino instead, with no native setup, and release builds drop the platform they're not on.

For the newest iOS look, go native. For a light layer over a lot of widgets, stay here.
[pub.dev](https://pub.dev/packages?q=platform+adaptive) lists both kinds.

---

## Getting started

```sh
flutter pub add platform_adaptive_widgets
```

Wrap your app in a `PlatformApp`, then use `PlatformXxx` widgets where you'd reach for Material or
Cupertino ones:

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

The same code is Material on an Android phone and Cupertino on an iPhone.

> **Heads up:** iOS and macOS get Cupertino, everything else Material, and the web goes by the
> browser's OS ([why](./APPENDIX.md#android-ios-only)).

**Translating your app?** Run `flutter pub add material_ui` too, so
[Flutter's generator](https://docs.flutter.dev/ui/internationalization) picks the translations these
widgets read. By hand, that's `GlobalMaterialLocalizations.delegates` from material_ui.

---

## See it live

The [`example/`](./example) app is an interactive catalog: a card per widget, most with a **property
editor** to drag a slider or pick a colour and watch it react. Its **About** tab
switches platform and theme live, to compare Material and Cupertino without rebuilding.

```sh
cd example
flutter run
```

It has 2 entry points: [`lib/main.dart`](./example/lib/main.dart) routes with the plain navigator,
[`lib/main_go_router.dart`](./example/lib/main_go_router.dart) with go_router.

---

## Widget catalog

Each widget renders the native counterpart listed. The `*Data` column is what tunes each side
([how](#customizing-per-platform)).

### Dialogs

| Widget / Function                                   | Material                                                                                    | Cupertino                                                                                                   | Data Classes                                              |
|-----------------------------------------------------|---------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------|
| `showPlatformDatePicker()`                          | `showDatePicker`                                                                            | `CupertinoDatePicker` under Cancel and Done, in `showCupertinoModalPopup`                                   | `MaterialDatePickerData`, `CupertinoDatePickerData`       |
| `showPlatformTimePicker()`                          | `showTimePicker`                                                                            | `CupertinoDatePicker` (time mode) under Cancel and Done, in `showCupertinoModalPopup`                       | `MaterialTimePickerData`, `CupertinoDatePickerData`       |
| `PlatformMenuPicker<T>`                             | `DropdownMenu` + `DropdownMenuEntry`                                                        | `CupertinoMenuAnchor` (≤5 items), `CupertinoPicker` in a popup (≤250) or a `CupertinoPageRoute` list (>250) | `MaterialMenuPickerData`, `CupertinoMenuPickerData`       |
| `PlatformActionsMenu` + `PlatformMenuAction`        | `MenuAnchor`, icons first, delete and discard in the error colour and confirmed in a dialog | `CupertinoMenuAnchor`, icons last, delete and discard in red and confirmed in an action sheet               | N/A                                                       |
| `openPlatformSheet<T>()` + `PlatformUnsavedChanges` | `showModalBottomSheet`, sized to its content                                                | `showCupertinoSheet` + `CupertinoPageScaffold`                                                              | N/A                                                       |
| `openPlatformFullscreenDialog<T>()`                 | `showDialog` + `Dialog.fullscreen` + `Scaffold`                                             | `CupertinoPageRoute` (`fullscreenDialog: true`) + `CupertinoPageScaffold`                                   | `MaterialFullscreenDialogData`                            |
| `showPlatformConfirm()` + `PlatformActionKind`      | `AlertDialog`, Cancel + a confirming action styled by `actionKind`                          | `CupertinoAlertDialog`, Cancel + a confirming action styled by `actionKind`                                 | `MaterialAlertDialogData`, `CupertinoAlertDialogData`     |
| `openPlatformRawDialog<T>()`                        | `showDialog` (no surface wrap)                                                              | `showCupertinoDialog` (no surface wrap)                                                                     | N/A (caller owns the surface)                             |
| `openPlatformRawModalBottomSheet<T>()`              | `showModalBottomSheet` (native Material)                                                    | smooth_sheets' `showModalSheet` + `Sheet`, sized to the content (no surface wrap)                           | `MaterialModalBottomSheetData`                            |
| `showPlatformChoices<T>()` + `PlatformChoice`       | `showModalBottomSheet` of `ListTile`s, icons first, delete and discard in the error colour  | `CupertinoActionSheet`, delete and discard on top in red, Cancel added                                      | `MaterialModalBottomSheetData`, `CupertinoModalPopupData` |
| `showPlatformToast()` + `PlatformToastAction`       | `SnackBar` + `SnackBarAction` via `ScaffoldMessenger`                                       | A banner the package draws, since iOS has no toast. Prefer showing the change itself there                  | `MaterialToastData`, `CupertinoToastData`                 |
| `showPlatformAcknowledge()`                         | `AlertDialog` + single OK action                                                            | `CupertinoAlertDialog` + single OK action                                                                   | `MaterialAlertDialogData`, `CupertinoAlertDialogData`     |

### Interaction

| Widget                                      | Material                                                                                                                                                                                                                                                                                                                                | Cupertino                                                                                                                                                                                                                                                                                                                    | Data Classes                                              |
|---------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------|
| `PlatformActionTile`                        | `ListTile`, in the error colour for a delete or discard, which can ask first in a dialog                                                                                                                                                                                                                                                | `CupertinoListTile` with an accent or red label, asking first in an action sheet                                                                                                                                                                                                                                             | N/A (flat params, no data classes)                        |
| `PlatformButton` + `PlatformButtonEmphasis` | `FilledButton`, `FilledButton.tonal`, `OutlinedButton` or `TextButton` by `emphasis`, the error colours for a delete or discard, through their `.icon` factories for `PlatformButton.icon`, and `IconButton`'s matching style for `PlatformButton.iconOnly`. While `isBusy`, a `LoadingIndicator` takes the icon's place, or the text's | `CupertinoButton.filled`, `.tinted`, `.tinted` in `systemGrey` or plain by `emphasis`, red for a delete or discard. `PlatformButton.icon` puts the icon and label in a `Row`, `PlatformButton.iconOnly` holds the icon alone. While `isBusy`, a `CupertinoActivityIndicator` takes the icon's place, or sits before the text | `MaterialButtonData`, `CupertinoButtonData`               |
| `PlatformCloseButton`                       | `CloseButton`                                                                                                                                                                                                                                                                                                                           | A round `CupertinoButton` with `CupertinoIcons.xmark`, drawn like UIKit's iOS 18 close button                                                                                                                                                                                                                                | N/A (flat params, no data classes)                        |
| `PlatformExpansionTile`                     | `ExpansionTile`                                                                                                                                                                                                                                                                                                                         | `CupertinoExpansionTile`                                                                                                                                                                                                                                                                                                     | `MaterialExpansionTileData`, `CupertinoExpansionTileData` |
| `PlatformFormSection`                       | Rows under a `titleSmall` header in the primary colour, as Android's settings groups have it, and a `bodyMedium` footer. Can pick one variant for its fields. Rows that come and go grow in and fade                                                                                                                                    | `CupertinoFormSection.insetGrouped`, its card straight on the page, rows that come and go fading in place                                                                                                                                                                                                                    | `MaterialFormSectionData`, `CupertinoFormSectionData`     |
| `PlatformMultiSelectList<T>`                | `CheckboxListTile`s, the box leading. In a `PlatformFormSection`, the header lines up with the section's                                                                                                                                                                                                                                | `CupertinoListTile`s with a trailing checkmark in a `CupertinoFormSection.insetGrouped`, or in a `PlatformFormSection`'s card with the header as a row above them                                                                                                                                                            | N/A (flat params, no data classes)                        |
| `PlatformScrollbar`                         | `Scrollbar`                                                                                                                                                                                                                                                                                                                             | `CupertinoScrollbar`                                                                                                                                                                                                                                                                                                         | `MaterialScrollbarData`, `CupertinoScrollbarData`         |
| `PlatformSearchBar`                         | `SearchBar`                                                                                                                                                                                                                                                                                                                             | `CupertinoSearchTextField`                                                                                                                                                                                                                                                                                                   | `MaterialSearchBarData`, `CupertinoSearchBarData`         |
| `PlatformSegmentButton<T>`                  | `SegmentedButton` + `ButtonSegment`                                                                                                                                                                                                                                                                                                     | `CupertinoSlidingSegmentedControl`                                                                                                                                                                                                                                                                                           | `MaterialSegmentButtonData`, `CupertinoSegmentButtonData` |
| `PlatformSingleSelectList<T>`               | `RadioListTile`s in a `RadioGroup`. In a `PlatformFormSection`, the header lines up with the section's                                                                                                                                                                                                                                  | `CupertinoListTile`s with a trailing checkmark in a `CupertinoFormSection.insetGrouped`, or in a `PlatformFormSection`'s card with the header as a row above them                                                                                                                                                            | N/A (flat params, no data classes)                        |
| `PlatformSlider`                            | `Slider`                                                                                                                                                                                                                                                                                                                                | `CupertinoSlider`                                                                                                                                                                                                                                                                                                            | `MaterialSliderData`, `CupertinoSliderData`               |
| `PlatformSwitch`                            | `Switch`                                                                                                                                                                                                                                                                                                                                | `CupertinoSwitch`                                                                                                                                                                                                                                                                                                            | `MaterialSwitchData`, `CupertinoSwitchData`               |
| `PlatformTextField`                         | `TextField`, outlined unless the app's theme picks a variant, its label floating or above it, an invalid `validity`'s message as its error, with M3's error icon                                                                                                                                                                        | `CupertinoTextField`, a row in a `PlatformFormSection` and the error in a `CupertinoFormRow`, its label as the placeholder or before the field                                                                                                                                                                               | `MaterialTextFieldData`, `CupertinoTextFieldData`         |
| `PlatformTextFormField`                     | `TextFormField`, outlined unless the app's theme picks a variant, its label floating or above it, errors with M3's error icon. A disabled field shows no error                                                                                                                                                                          | `CupertinoTextFormFieldRow`: a row in a `PlatformFormSection`, a bordered field outside one, its label as the placeholder or before the field                                                                                                                                                                                | `MaterialTextFormFieldData`, `CupertinoTextFormFieldData` |

### Layout

| Widget                                                           | Material                                                                                                                                                   | Cupertino                                                                                                                                                               | Data Classes                                                                                          |
|------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------|
| `PlatformApp` / `PlatformApp.router`                             | `MaterialApp` / `MaterialApp.router`                                                                                                                       | `CupertinoApp` / `CupertinoApp.router`                                                                                                                                  | `MaterialAppData`, `CupertinoAppData` (shared config is flat on the widget)                           |
| `PlatformAppBar` + `PlatformBarAction` + `PlatformRequiredInput` | `AppBar`, each action an `IconButton` with its label as the tooltip, or a `TextButton`. A `.debounced` one shows a `LoadingIndicator` while slow work runs | `CupertinoNavigationBar`, each action a flush `CupertinoButton`, the primary one semibold. A `.debounced` one shows a `CupertinoActivityIndicator` while slow work runs | `MaterialAppBarData`, `CupertinoNavigationBarData`. A bar of your own implements `PlatformAppBarData` |
| `PlatformBottomActions` + `PlatformBottomAction`                 | `OutlinedButton`, then `FilledButton`, side by side at the end. A `.debounced` one shows a `LoadingIndicator` while slow work runs                         | Large `CupertinoButton.filled` over a grey `.tinted` one, full width. A `.debounced` one shows a `CupertinoActivityIndicator` before its label while slow work runs     | N/A (flat params, no data classes)                                                                    |
| `PlatformScaffold`                                               | `Scaffold`                                                                                                                                                 | `CupertinoPageScaffold`                                                                                                                                                 | `MaterialScaffoldData`, `CupertinoScaffoldData`                                                       |
| `PlatformTabScaffold`                                            | `Scaffold` + `NavigationBar` + `NavigationDestination`                                                                                                     | `CupertinoTabScaffold` + `CupertinoTabBar` + `CupertinoTabView`                                                                                                         | `MaterialTabScaffoldData`, `TabDestination`                                                           |

### Painting

| Widget                      | Material                    | Cupertino                                         | Data Classes                                                      |
|-----------------------------|-----------------------------|---------------------------------------------------|-------------------------------------------------------------------|
| `PlatformListTile`          | `ListTile`                  | `CupertinoListTile` / `CupertinoListTile.notched` | `MaterialListTileData`, `CupertinoListTileData`                   |
| `PlatformLoadingIndicator`  | `LoadingIndicator`          | `CupertinoActivityIndicator`                      | N/A (flat params, no data classes)                                |
| `PlatformProgressBar`       | `LinearProgressIndicator`   | `CupertinoLinearActivityIndicator`                | `MaterialProgressBarData`, `CupertinoProgressBarData`             |
| `PlatformProgressIndicator` | `CircularProgressIndicator` | `CupertinoActivityIndicator`                      | `MaterialProgressIndicatorData`, `CupertinoProgressIndicatorData` |

#### Icons

`PlatformIcons` draws each look's own icon for an idea, and `PlatformGlyphs` one shape on both
looks. Release builds keep only their own look's icons.

```dart
Icon(PlatformIcons.close) // Icons.close_outlined on Material, CupertinoIcons.xmark on Cupertino
```

Add [`cupertino_icons`](https://pub.dev/packages/cupertino_icons) to your app, which the package
leaves to you. The
[API docs](https://pub.dev/documentation/platform_adaptive_widgets/latest/platform_adaptive_widgets/PlatformIcons-class.html)
list every getter, and the example's Icons tab draws and searches them.
[`doc/icons/`](https://github.com/LahaLuhem/platform_adaptive_widgets/tree/master/doc/icons) holds
the pairing rules and the data behind them.

Some ideas have an icon on one look only, so they have no getter. Write your own the same way, from
any icon font, and release builds still drop the other look's icon:

```dart
abstract final class AppIcons {
  static IconData get delivery => switch (designLanguage) {
    .material => Icons.local_shipping_outlined,
    .cupertino => CupertinoIcons.cube_box,
  };
}
```

### Where an action goes

| The action                                                 | Goes in                                 | Guidelines                                                                                                                                                                       |
|------------------------------------------------------------|-----------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Finishes the sheet or screen, like Save or Done            | The bar's `primaryAction`               | [HIG sheets](https://developer.apple.com/design/human-interface-guidelines/sheets), [M3 full-screen dialog](https://m3.material.io/components/dialogs/specs)                     |
| Is a tool for what's on screen, like Share or Edit         | The bar's `actions`                     | [HIG toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars)                                                                                           |
| Moves on from the content above it, like Continue or Next  | `PlatformBottomActions.primaryAction`   | [HIG entering data](https://developer.apple.com/design/human-interface-guidelines/entering-data), [M3 toolbars](https://m3.material.io/components/toolbars/guidelines)           |
| Is the other way on from there, like Not Now               | `PlatformBottomActions.secondaryAction` | [HIG buttons](https://developer.apple.com/design/human-interface-guidelines/buttons), [M3 buttons](https://m3.material.io/components/buttons/guidelines)                         |
| Acts on the thing shown, like Delete or Add Field          | `PlatformActionTile`                    | [SwiftUI Button](https://developer.apple.com/documentation/swiftui/button), [M3 lists](https://m3.material.io/components/lists/guidelines)                                       |
| Answers what happens next, like Delete Draft or Save Draft | `showPlatformChoices`                   | [HIG action sheets](https://developer.apple.com/design/human-interface-guidelines/action-sheets), [M3 bottom sheets](https://m3.material.io/components/bottom-sheets/guidelines) |

Give each action one place, so a Save in the bar isn't repeated at the bottom. Cancel needs none: a
sheet already has its way out.

<details>
<summary><b>Utilities</b>: generic platform widgets, theme access, value selectors, extensions, and models</summary>

#### Generic Platform Widgets

Extend `PlatformWidgetBase` for a widget of your own, or switch on `designLanguage` for a one-off
([how](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/design_language.md)).
The 2 builder widgets keep the other look in release builds, so they're deprecated:

| Widget                  | Description                                                                                    |
|-------------------------|------------------------------------------------------------------------------------------------|
| `PlatformWidgetBase`    | Fill in `buildMaterial` and `buildCupertino`, and release builds keep only the look they show. |
| `PlatformWidget`        | Deprecated. A builder per platform.                                                            |
| `PlatformWidgetBuilder` | Deprecated. `PlatformWidget` with a shared `child`.                                            |

#### Platform Theme

`PlatformTheme.of(context)` reads these on either platform:

| Property                  | Material                                                                          | Cupertino                                            |
|---------------------------|-----------------------------------------------------------------------------------|------------------------------------------------------|
| `barBackgroundColor`      | `AppBarTheme.of(context).backgroundColor`, else `colorScheme.surface`             | `CupertinoTheme.of(context).barBackgroundColor`      |
| `primaryColor`            | `Theme.of(context).colorScheme.primary`                                           | `CupertinoTheme.of(context).primaryColor`            |
| `primaryContrastingColor` | `Theme.of(context).colorScheme.onPrimary`                                         | `CupertinoTheme.of(context).primaryContrastingColor` |
| `scaffoldBackgroundColor` | `Theme.of(context).scaffoldBackgroundColor`                                       | `CupertinoTheme.of(context).scaffoldBackgroundColor` |
| `selectionHandleColor`    | `TextSelectionTheme.of(context).selectionHandleColor`, else `colorScheme.primary` | `CupertinoTheme.of(context).selectionHandleColor`    |

#### Platform value selectors

Switch on `designLanguage`, one look per case, or read `isMaterial` / `isCupertino` right in an
`if`, and release builds drop the other look
([how](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/design_language.md)).
The value selectors keep it instead
([measured](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/costs.md#both-looks-in-one-call)),
so they're deprecated:

| Helper                                            | Description                                                     |
|---------------------------------------------------|-----------------------------------------------------------------|
| `designLanguage`                                  | Which look the widgets use. Switch on it to match them.         |
| `isMaterial`, `isCupertino`                       | Whether the widgets draw that look, for something only it gets. |
| `platformValue<T>(material:, cupertino:)`         | Deprecated. The value for the current platform.                 |
| `platformValueNullable<T>(material:, cupertino:)` | Deprecated. Nullable variant of `platformValue`.                |
| `platformLazyValue<T>(material:, cupertino:)`     | Deprecated. Calls only the current platform's callback.         |
| `platformLazyNullable<T>(material:, cupertino:)`  | Deprecated. Nullable variant of `platformLazyValue`.            |
| `platformIcon(material:, cupertino:)`             | Deprecated. `PlatformIcons` replaces it.                        |

#### Other Extensions

| Extension                          | Description                        |
|------------------------------------|------------------------------------|
| `TimeOfDayExtensions.toDateTime()` | Converts `TimeOfDay` → `DateTime`. |

#### Models

| Model                      | Description                                                                                                                                                                                              |
|----------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `Date`, `Month`, `Weekday` | Calendar value types taken by `showPlatformDatePicker`. Re-exported from [`minted_chronology`](https://pub.dev/packages/minted_chronology), which refuses impossible dates instead of rolling them over. |
| `PlatformAdaptiveIcons`    | Deprecated. A holder for an app's icon getters. `PlatformIcons` replaces it.                                                                                                                             |
| `PlatformValidity`         | Whether a `PlatformTextField`'s value passed its checks, from any form library.                                                                                                                          |
| `PlatformLabelPosition`    | Where a text field's label sits: in the field, or outside it.                                                                                                                                            |
| `CupertinoTextFieldStyle`  | A Cupertino text field's look off a section, SwiftUI's `bordered` or `plain`.                                                                                                                            |
| `MaterialTextFieldVariant` | M3's filled or outlined text field, for every field in a `PlatformFormSection`.                                                                                                                          |

</details>

---

## Customizing per platform

What both platforms share sits on the widget: callbacks, values, controllers, and visuals that mean
the same on each side, like a tint. What's platform-specific goes in optional records, a
`MaterialXxxData` for Material and a `CupertinoXxxData` for Cupertino. Most of the time you'll touch
neither.

```dart
PlatformButton.icon(
  onPressed: _add,
  emphasis: .high, // FilledButton.icon on Material, CupertinoButton.filled on Cupertino
  icon: const Icon(Icons.add),
  label: const Text('Add'),
  cupertinoButtonData: const CupertinoButtonData(pressedOpacity: 0.6), // Cupertino-only tuning
)
```

[`APPENDIX.md`](./APPENDIX.md#field-classification) has the rule for where a property goes.

---

## Compile-time platform pruning, verified

The platform you're not on is gone from your release build. The compiler already knows
`designLanguage` there, so it drops the other look's branches.

2 CI checks hold it on every PR:

- **A guard** ([`test/guards/aot_pruning.dart`](./test/guards/aot_pruning.dart)) fails on code the
  compiler can't prune.
- **A size check** ([`tool/check_size_regression.dart`](./tool/check_size_regression.dart)) builds
  for Android and iOS, and fails if either keeps more of the other look than its budget, or any of
  its icons.

How it works is in [`APPENDIX.md`](./APPENDIX.md#aot-pruning-rules), the byte counts in
[`doc/costs.md`](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/costs.md).
Branching on the look yourself?
[`doc/design_language.md`](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/design_language.md)
shows the shapes that stay pruned.

---

## Coming from flutter_platform_widgets?

This package continues
[flutter_platform_widgets](https://pub.dev/packages/flutter_platform_widgets), with the same
`PlatformXxx` names. What changed:

- Some jobs get their own entry point instead of a generic dialog or sheet: `showPlatformConfirm`,
  `showPlatformChoices`, `PlatformActionsMenu`.
- Per-platform tweaks go through typed records ([how](#customizing-per-platform)).
- It covers Material and Cupertino only, and CI checks the pruning.

The [widget catalog](#widget-catalog) maps what you use today.

---

## Contributing

Issues and PRs welcome. [`CONTRIBUTING.md`](./CONTRIBUTING.md) says what a PR needs.

### Optional: AI-agent discovery symlinks

`AGENTS.md` and `CLAUDE.md` live under `.ai/`. Coding agents look for them at the root, so if you
use one, add the gitignored symlinks once:

```bash
ln -s .ai/AGENTS.md AGENTS.md
ln -s .ai/CLAUDE.md CLAUDE.md
ln -s .ai/AGENTS.md example/AGENTS.md
ln -s .ai/AGENTS.md example/CLAUDE.md
```

Nothing in the build or CI needs them ([why `.ai/`](./APPENDIX.md#ai-files-symlinked)).

## Contributors

<a href="https://github.com/LahaLuhem/platform_adaptive_widgets/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=LahaLuhem/platform_adaptive_widgets" alt="Contributors"/>
</a>

Made with [contrib.rocks](https://contrib.rocks).

## Authors

- [@LahaLuhem](https://www.github.com/LahaLuhem)

## Used By

- Didata Automatisering B.V
- Dimerce B.V
