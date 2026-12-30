## [Unreleased]
### Added
- \[#113\] PlatformIcons: icons for what they mean
- \[#113\] PlatformGlyphs: icons for their shape
- \[#114\] openPlatformSheet, openPlatformFullscreenDialog, openPlatformRawDialog and openPlatformRawModalBottomSheet: their future completes once the content is gone, so you can dispose what it used right after
- \[#114\] appBarListenable on openPlatformSheet and openPlatformFullscreenDialog, for a bar that follows state kept outside them
- \[#114\] PlatformRequiredInput, for PlatformBarAction.requiredInput: iOS holds the action until its input is in, Android asks for it on a tap
- \[#119\] PlatformChoice.icon: a choice with an icon on Material. iOS action sheets have none
- \[#119\] MenuPickerItem.icon and PlatformMenuAction.icon, any widget, drawn on both looks
- \[#123\] PlatformActionTile: a row that acts on what's shown, like Delete Contact. A delete or discard is red, and can ask first
- \[#123\] PlatformBottomActions: 1 or 2 buttons that stay at the bottom of a sheet or page, like Continue and Not Now
- \[#125\] CupertinoFormSectionData.cardColor, the colour of a form section's card on iOS
- \[#126\] PlatformLoadingIndicator: a spinner for waits of up to 5 seconds, which a quick load doesn't flash
- \[#138\] PlatformButton.isBusy, which shows the platform's spinner and ignores taps while its work runs
- CupertinoSearchBarData.smartDashesType and smartQuotesType
- PlatformTabScaffold.tabBody, for 1 widget that shows every tab, like go_router's StatefulShellRoute.indexedStack

### Changed
- Bumps material\_ui to 1.14.0
- \[#111\] On Android, PlatformFormSection's rows move on M3's standard springs, and settle sooner
- \[#123\] On Android, a busy PlatformBarAction.debounced shows M3's loading indicator, not a circle
- \[#137\] On iOS, a PlatformListTile in a MergeSemantics with its switch reads as disabled only when both are, as on Android
- A 2nd tap on the open tab of a PlatformTabScaffold scrolls its page to the top. With pages pushed over it, iOS goes back to the tab's first page instead
- On Android, changing PlatformTabScaffold.selectedIndex opens that tab, as on iOS
- PlatformTabScaffold.tabBodyBuilder needs an onTabDestinationTap, since only the app can switch those tabs
- On iOS, the date and time pickers have Cancel and Done. A tap outside before turning the wheel returns null, not the day or time it shows
- On iOS, the date and time pickers' builder wraps the whole popup, buttons included, not only the wheel
- On iOS, toasts show one at a time, as on Android, and a swipe up closes one
- On iOS, showPlatformToast needs a PlatformApp
- PlatformApp.shortcuts takes any ShortcutActivator, like SingleActivator. shortcuts and actions now add to Flutter's own, so Tab and the arrow keys keep working
- On Android, a PlatformFormSection with no rows and a PlatformMultiSelectList with no options assert, as on iOS

### Deprecated
- \[#114\] showPlatformSheet, showPlatformFullscreenDialog, showPlatformRawDialog and showPlatformRawModalBottomSheet complete at the pop, while the content is still up. Use their open\* twins
- \[#119\] MenuPickerItem.iconData and PlatformMenuAction.iconData. Use their icon, which takes any widget
- \[#125\] CupertinoFormSectionData.backgroundColor. Colour the page with PlatformScaffold.backgroundColor, since it shows there now
- \[#126\] Leaving out PlatformTextField.label, or semanticsLabel on PlatformProgressIndicator and PlatformProgressBar. Pass null to those 2 if the page already says what's loading
- PlatformSearchBar.smartDashesType and smartQuotesType. Set them on CupertinoSearchBarData, since only the iOS keyboard reads them
- CupertinoSearchBarData.enableIMEPersonalizedLearning, which only the Android keyboard reads
- CupertinoDatePickerData.selectableDayPredicate, which never did anything. Pass showPlatformDatePicker's own
- kDefaultPlatformAcknowledgeOkLabel, since OK is in the app's language now
- MaterialScaffoldData.kDefaultBottomSheetScrimBuilder. Use Scaffold's own bottomSheetScrimBuilder
- kDefaultMaterialDialogUseSafeArea, which does nothing

### Fixed
- \[#121\] A delete or discard stays red over an app theme's own colours, and a filled one's label is white on iOS
- \[#123\] On Android, the spinner of a busy PlatformBarAction.debounced no longer stretches a button smaller than it
- \[#124\] An iOS sheet with unsavedChanges can be swiped: it closes until something changes, then asks first
- \[#124\] On iOS, a swipe asks a PopScope in an openPlatformSheet's body before closing it
- \[#125\] On iOS, form sections and select lists no longer paint a grey band across the page. On a white one, their card is light grey instead
- \[#125\] On iOS, CupertinoDatePickerData.backgroundColor fills the whole date and time popup, not only the wheel
- \[#135\] On iOS, disabling a text field in a form section, or a plain one, no longer draws a grey box or resets its prefix and suffix
- \[#135\] Disabling a text field disables each PlatformButton and PlatformMenuPicker in it, for the keyboard and screen readers too
- \[#135\] On iOS, a disabled text field's icons go grey, unless they have their own colour
- \[#137\] On iOS, VoiceOver keeps its place when a button, bar action, menu picker, list tile or a form's select list turns off or on
- \[#137\] On iOS, a PlatformListTile with nothing to tap is read in one go, subtitle included
- \[#137\] On iOS, a PlatformButton in a disabled PlatformListTile is read on its own, not as part of a dimmed row
- \[#138\] A primaryAction made with PlatformBarAction.debounced keeps its spinner when its label changes while its work runs, and a 2nd tap no longer runs the work again
- \[#138\] A busy PlatformBarAction.debounced keeps the keyboard's focus, so a 2nd Enter no longer presses the button that had it before
- On iOS, PlatformTabScaffold stays on its tab when the app doesn't switch, like for a tab that asks for a login first
- PlatformTabScaffold.restorationId brings the open tab back
- PlatformTabScaffold no longer crashes when its last tab goes while it's open
- On Android, coming back to a tab no longer opens the keyboard again, and a hardware keyboard gets from the tab to the bar
- On Android, a field above the tabs keeps its focus while the app rebuilds
- A PlatformScrollbar shows in every tab, and iOS's tap on the status bar scrolls only the open one
- On iOS, showPlatformDatePicker without an initialDate opens on the day nearest today. A range that ended today failed an assert before
- On iOS, showPlatformDatePicker never returns a day that selectableDayPredicate blocks
- On iOS, a toast can be sent from PlatformApp.builder or a navigatorKey's context
- OK in showPlatformAcknowledge, Close on iOS and the name of Android's error icon are in the app's language
- On Android, PlatformTheme.primaryColor, barBackgroundColor and selectionHandleColor are the colours the widgets draw in. In a dark theme, primaryColor was nearly black
- On iOS, PlatformScrollbar's thickness and radius work
- On desktop, PlatformScrollbar no longer shows next to a 2nd bar of Flutter's
- On Android, PlatformSegmentButton takes a null selectedChoice without emptySelectionAllowed
- On Material, PlatformSwitch.mouseCursor follows the switch's state. It always showed the disabled one

## [3.3.0] - 2026-12-12
### Added
- \[#105\] PlatformWidgetBase: for an app widget with a look per platform
- \[#109\] PlatformTextFormField: a text field that validates through Flutter's Form
- \[#109\] PlatformFormSection: which groups a form's rows: inset-grouped on iOS, a headed section on Android
- \[#109\] labelPosition on both text fields, to put the label outside the field
- \[#109\] PlatformTextField.label, its name, and PlatformTextField.validity, the error to show
- \[#109\] CupertinoTextFieldData.style, bordered or plain, and MaterialFormSectionData.fieldVariant, filled or outlined fields in a section
- \[#109\] CupertinoFormSectionData.backgroundColor, the colour around a form section's card on iOS

### Changed
- Require Flutter 3.50 and Dart 3.14
- \[#109\] Bumps cupertino\_ui to 1.1.8 and material\_ui to 1.13.0
- \[#109\] Material text fields go outlined where the app's theme picks no variant
- \[#109\] Material text field errors keep their line, wrap uncut and show an error icon
- \[#109\] On iOS, PlatformTextField is a row in a PlatformFormSection, and screen readers always hear its label
- \[#109\] On iOS, select lists head like a form section, and join one they sit in
- \[#109\] A disabled text field shows no error
- \[#111\] PlatformFormSection animates rows that come and go: they grow in on Android and fade in place on iOS

### Deprecated
- \[#105\] platformValue and co keep both looks in release builds. Switch on designLanguage instead
- \[#105\] PlatformWidget and PlatformWidgetBuilder, for the same reason. Extend PlatformWidgetBase, or switch on designLanguage for a one-off
- \[#109\] PlatformTextField's one-platform settings, like smartDashesType and enableSuggestions. Set them on CupertinoTextFieldData and MaterialTextFieldData
- \[#109\] The text field records' decoration, ignored from now. The app's InputDecorationTheme draws Material's look, CupertinoTextFieldData.style iOS's

### Fixed
- \[#109\] A sheet with unsaved changes asks before an Android swipe closes it
- \[#109\] Select list headers read to screen readers on their own, as headings

## [3.2.0] - 2026-11-21
### Added
- \[#91\] PlatformCloseButton, a close button for content with no bar
- \[#94\] PlatformBarAction.debounced, a bar action that ignores taps and shows a spinner while its work runs

### Changed
- Bumps cupertino\_ui to 1.1.7 and material\_ui to 1.11.1
- \[#99\] PlatformButton defaults to medium on Cupertino, and toast actions fill their banner

### Fixed
- \[#91\] Raw bottom sheet closes like an iOS sheet, and screen readers can close Cupertino popups

## [3.1.0] - 2026-11-05
### Fixed
- Cupertino toast text follows the theme

## [3.0.0] - 2026-11-04
Widgets now pair by the job they do, not the nearest look-alike, so each platform gets what the HIG
or M3 asks for. Many old APIs are gone. Removed mentions the ones to now use

### Added
- \[#52\] `PlatformProgressBar(value:)`: determinate bar, both looks
- \[#61\] `designLanguage`, to match your own code to the widgets
- \[#57\] Menu picker: own page past 250 items on Cupertino
- \[#58\] `showPlatformConfirm`, Cancel included, styled by `PlatformActionKind`
- \[#48\] `showPlatformChoices`: action sheet on iOS, sheet of rows on Android
- \[#49\] `PlatformActionsMenu`: pull-down on iOS, M3 menu on Android, confirms destructive items
- \[#55\] `PlatformButton.actionKind`: delete and discard in red
- \[#55\] `PlatformButton.iconOnly`, its label the tooltip and screen-reader name
- \[#55\] `PlatformBarAction`: `PlatformAppBar.actions` and `primaryAction`, each look's own bar buttons
- \[#47\] `showPlatformSheet`: content or a short task in a sheet, iOS's sheet or M3's bottom sheet
- \[#47\] `PlatformUnsavedChanges`: closing a sheet with unsaved changes asks first
- \[#47\] `useSafeArea` keeps a body that doesn't scroll clear of the bars: `PlatformScaffold`, `showPlatformSheet`, `showPlatformFullscreenDialog`
- \[#53\] `PlatformMultiSelectList`: checkmark rows on iOS, checkboxes on Android
- \[#54\] `PlatformSingleSelectList`: checkmark rows on iOS, radios on Android
- \[#45\] Date picker: Material day and weekday builders
- \[#82\] Select lists: `isEnabled`, and `widgetKey` on the list
- \[#82\] `PlatformProgressBar.height`, both looks
- \[#82\] `PlatformTextField.enableInlinePrediction`

### Changed
- \[#46\] Full-screen dialog: slide-up page on iOS, edge to edge on Android
- **BREAKING** \[#46\] `showPlatformFullscreenDialog` takes the page's bar + body `builder`. `backgroundColor` flat, `anchorPoint` into `MaterialFullscreenDialogData`
- \[#51\] Toast action on iOS too, waits for a tap
- \[#52\] `PlatformProgressIndicator`: spinner only, read by VoiceOver
- **BREAKING** \[#52\] `value`, `semanticsLabel`, `semanticsValue` out of `MaterialProgressIndicatorData`, label flat on the widget
- \[#61\] Renders on every platform: Cupertino on iOS and macOS, Material elsewhere (used to throw)
- \[#61\] `buildMaterial` / `buildCupertino` no longer callable from outside
- \[#57\] Menu picker's wheel reports each stop, follows the app's value
- \[#57\] Menu picker ignores re-picking the current value
- **BREAKING** \[#58\] `MaterialAlertDialogData.actionsOverflowDirection` non-null, default `up`
- **BREAKING** \[#48\] Modal bottom sheets: flat `barrierDismissible` and `barrierColor`
- **BREAKING** \[#55\] `PlatformButton` needs `emphasis`: ranks the same on both looks
- **BREAKING** \[#55\] `PlatformAppBar.leading` per look, in `MaterialAppBarData` / `CupertinoNavigationBarData`
- **BREAKING** \[#55\] `showPlatformFullscreenDialog`'s bar is an `appBarBuilder`, given the dialog's context
- **BREAKING** \[#47\] `PlatformAppBar` in a sheet shows the sheet's close X or Cancel
- **BREAKING** \[#69\] `PlatformMenuPicker.items`, `PlatformSegmentButton.choices`: a `Set`, so options can't repeat
- \[#73\] A field left out sends upstream's own default, so a plain widget acts like the one it wraps
- \[#73\] `centerTitle`, `titleAlignment` and the text field's cursor default to `null`: the theme and platform decide (Material)
- \[#73\] Sheets and choices open on the nearest navigator (Material)
- \[#73\] Left-out `clipBehavior` no longer clips a style's builder, left-out `enableFeedback` ignores `ListTileTheme` (Material)
- **BREAKING** \[#73\] `*Data` records can't be `null`: each defaults to its empty record
- **BREAKING** \[#73\] Pickers' `barrierDismissible` is a `bool`, sheets' and choices' `useRootNavigator` a `bool?`
- **BREAKING** \[#45\] Pickers' `requestFocus` moved to `CupertinoDatePickerData`
- **BREAKING** \[#82\] `disabledChildren` flat on `PlatformSegmentButton`, disables on Android too. `CupertinoSegmentButtonData` loses it and its `<T>`, `kDefaultCupertinoSegmentButtonDisabledChildren` is `kDefaultPlatformSegmentButtonDisabledChildren`
- \[#84\] Delete and discard in M3's error colours: buttons, confirm, choices, actions menu (Material)

### Fixed
- \[#56\] Menu picker: same behaviour on both looks
- \[#49\] Menu picker keeps its checkmark at accessibility text sizes (Cupertino)
- \[#49\] Untitled alert: M3's top padding (Material)
- \[#47\] Text field draws its rounded border (Cupertino)
- \[#71\] VoiceOver reads disabled widgets as dimmed, buttons offer no dead tap (Cupertino)
- \[#69\] Open menu picker follows the app's new items, an open menu stays open past 5 (Cupertino)
- \[#69\] Segment button asserts on 1 choice or a selection outside them (Material)
- \[#73\] Text field and search bar: copy and paste menu and autofill
- \[#73\] Bar hairline, gray placeholder, date and time pickers close on a tap outside (Cupertino)
- \[#73\] Expansion tile chevron, button role on low buttons and tappable tiles, full-screen dialog clears the keyboard at once (Material)
- \[#82\] Menu picker puts `widgetKey` on the picker it builds

### Removed
- **BREAKING** \[#51\] `MaterialToastData.action`, `.persist`, `PlatformToastClosedReason`: use flat `action`
- **BREAKING** \[#61\] `isAndroid`, `isIOS`: use `designLanguage` or `defaultTargetPlatform`
- **BREAKING** \[#58\] `showPlatformAlertDialog`, `PlatformDialogAction`: use `showPlatformConfirm` or `showPlatformAcknowledge`
- **BREAKING** \[#46\] `showPlatformFullscreenDialog`'s `materialBuilder`, `cupertinoBuilder`, `barrier*`, and `MaterialFullscreenDialogData.useSafeArea`
- **BREAKING** \[#48\] `MaterialModalBottomSheetData.isDismissible`, `CupertinoModalPopupData.barrierColor` / `.barrierDismissible`, their 3 `kDefault*` constants
- **BREAKING** \[#55\] `MaterialButtonVariant`, `CupertinoButtonVariant`: use `PlatformButton.emphasis`
- **BREAKING** \[#55\] `PlatformButton.icon`'s `iconAlignment`: the icon leads on both looks
- **BREAKING** \[#47\] `showPlatformDialog`, `MaterialDialogData`: use `showPlatformSheet`, or `showPlatformRawDialog` for your own surface
- **BREAKING** \[#50\] `showPlatformModalBottomSheet`: use `showPlatformSheet`, or `showPlatformRawModalBottomSheet` for your own surface
- **BREAKING** \[#53\] `PlatformCheckbox`, `MaterialCheckboxData`, `CupertinoCheckboxData`: use `PlatformMultiSelectList`
- **BREAKING** \[#54\] `PlatformRadio`, `PlatformRadioGroupBuilder`, `MaterialRadioData`, `CupertinoRadioData`: use `PlatformSingleSelectList`
- **BREAKING** \[#73\] `MaterialListTileData.internalAddSemanticForOnTap`, a flag Flutter calls temporary
- **BREAKING** \[#73\] `kDefaultListTileTitleAlignment`, `kDefaultListTileInternalAddSemanticForOnTap`, `kDefaultMaterialAlertDialogActionsOverflowDirection`, `kDefaultCupertinoListTileIsNotched`, `kDefaultCupertinoMenuPickerUseIconButtonVariant`, `CupertinoNavigationBarData.kLarge` and the 7 `kDefaultCupertinoToast*`: their values sit in the signatures

## [2.2.0] - 2026-09-13
### Added
- \[#24\] Put a compiler behind the API-doc examples

## [2.1.2] - 2026-08-15
### Changed
- Upgrade to Flutter 3.47 / Dart 3.13
- Bump material\_ui + cupertino\_ui bumped to ^1.0.0

## [2.1.1] - 2026-07-23
### Added
- Widget parity test

### Changed
- \[#9\] Create initital depandabot workflow
- Refactor to the docker-based linters
- material\_ui + cupertino\_ui bumped to ^0.0.2

### Fixed
- some material and cupertino references from the SDK were still present, leaking conflicting class symbols

## [2.1.0] - 2026-06-09
### Added
- \[#6\] Property playground added for the example app
- showPlatformRawDialog for maximum control
- showPlatformRawModalBottomSheet for maximum control

### Changed
- Dialogs and bottom-modal-sheet for iOS automatically added CupertinoPopupSurface to mirror Material

## [2.0.0] - 2026-06-06
### Added
- PlatformToast (showPlatformToast): a transient, self-dismissing message - Material SnackBar on Android and a custom HUD-style banner on iOS; configured via MaterialToastData / CupertinoToastData
- PlatformAcknowledge (showPlatformAcknowledge): a must-acknowledge single-OK alert built on showPlatformAlertDialog
- showPlatformFullscreenDialog (with MaterialFullscreenDialogData): split out of showPlatformDialog; wraps content in Dialog.fullscreen and exposes only the fullscreen-valid Material knobs
- PlatformModalBottomSheet is now configurable via MaterialModalBottomSheetData / CupertinoModalPopupData, with per-platform materialBuilder / cupertinoBuilder
- PlatformButton.icon constructor and the MaterialButtonVariant.tonal variant (FilledButton.tonal)
- PlatformRadioGroupBuilder: a convenience widget bundling RadioGroup with a Wrap layout
- New per-platform fields: MaterialAppBarData.automaticallyImplyActions, CupertinoNavigationBarData.large, MaterialScaffoldData.bottomNavigationBar, MaterialSliderData.showValueIndicator, MaterialExpansionTileData.statesController, a new CupertinoSliderData, and the widget-level PlatformListTile.isEnabled

### Changed
- \[#4\] Debloated widget params across the package: shared functional params (value, callbacks, content slots, focusNode, autofocus, enabled, controller) are now flat params directly on each PlatformXxx widget, and the MaterialXxxData / CupertinoXxxData classes are slimmed to platform-only overrides. The enabled flag is renamed isEnabled; primary callbacks (onPressed / onChanged / onSelectionChanged) are now required and non-null (disable via isEnabled instead of a null callback); the per-Data widgetKey is dropped in favor of the widget-level widgetKey
- showPlatformDialog: dropped PlatformDialogData and the per-platform Material flat knobs (now on MaterialDialogData); added flat anchorPoint / barrierColor / barrierDismissible / barrierLabel / routeSettings / useRootNavigator / requestFocus; fullscreen moved to the new showPlatformFullscreenDialog
- showPlatformAlertDialog: removed the data-object params; renamed key to widgetKey; actions is now non-null (defaults to an empty list); added the flat barrier / route args
- PlatformMenuPicker: MaterialMenuPickerData and CupertinoMenuPickerData no longer take leadingIcon or labelText - set them on the widget instead
- showPlatformModalBottomSheet: builder is now optional, with materialBuilder / cupertinoBuilder for per-platform content (mutually exclusive with builder); added routeSettings / useRootNavigator / anchorPoint / requestFocus
- PlatformButton: child is now positional and onPressed is required; mouseCursor moved to CupertinoButtonData / Material style; MaterialButtonData no longer carries icon / label / iconAlignment (use PlatformButton.icon)
- PlatformTextField: shared text-field params are now flat on the widget (the PlatformTextFieldData base class is gone); added flat hintText / prefix / suffix
- PlatformSegmentButton: the selection param is now the public selectedChoice; choices / segmentBuilder / onSelectionChanged are required and non-null; MaterialSegmentButtonData is no longer generic
- PlatformExpansionTile: title and child are required and non-null; MaterialExpansionTileData no longer accepts children (single-child only - wrap multiple in a Column)
- PlatformListTile: title is now required and non-null; the common slots moved from the per-platform data classes onto the widget
- PlatformApp: the AppData hierarchy is flattened onto PlatformApp / PlatformApp.router (app-level params such as title, locale, localizationsDelegates, builder and routing); materialAppData / cupertinoAppData now hold only platform-specific fields
- PlatformTabScaffold: redesigned - tabDestinations and selectedIndex are now required and non-null; MaterialTabScaffoldData is a thin MaterialScaffoldData subclass with its tab fields removed
- Example app rebuilt as an interactive, platform-switching widget showcase

### Fixed
- showPlatformDialog: the centered-only Material knobs (alignment, shape, clipBehavior, constraints, elevation, insetPadding, shadowColor, surfaceTintColor) are no longer silently dropped when shown fullscreen - they now live on MaterialDialogData under showPlatformDialog
- PlatformMenuPicker (iOS wheel): the modal picker now opens highlighted on the current selection instead of always the first item
- PlatformSearchBar (Cupertino): default itemColor changed from placeholderText to secondaryLabel and default padding to EdgeInsets.symmetric(horizontal: 5.5, vertical: 8), matching upstream CupertinoSearchTextField
- PlatformButton: the tonal and tonalIcon variants are now supported, and the Cupertino filled / tinted variants honor isEnabled
- PlatformDialogAction: a null onPressed now genuinely disables the action on both platforms instead of wiring an always-present no-op
- PlatformExpansionTile (Material): expanded-alignment and feedback defaults now defer to the Material theme instead of being hard-coded

### Removed
- PlatformSimpleAlert (showPlatformSimpleAlert): split into showPlatformToast (its SnackBar half) and showPlatformAcknowledge (its alert half)
- PlatformRadioGroup and PlatformRadioGroupData: replaced by PlatformRadio (a single leaf radio that requires an ancestor RadioGroup) plus PlatformRadioGroupBuilder; the PlatformRadioData base class and the ValueAndButton typedef are also removed
- PlatformAlertDialogActionButton: renamed to PlatformDialogAction
- The shared cross-platform data base classes PlatformDialogData, PlatformTextFieldData, PlatformSearchBarData, PlatformCheckboxData, PlatformSwitchData and PlatformSliderData (their fields are now flat on the widgets)
- AppData, PlatformAppRouterData, MaterialAppRouterData and CupertinoAppRouterData, along with PlatformApp.appData and the router-data params - flattened onto PlatformApp
- CupertinoTabScaffoldData and PlatformTabScaffold.cupertinoTabScaffoldData; the tab fields on MaterialTabScaffoldData; MaterialListTileData.enabled (now PlatformListTile.isEnabled); and MaterialProgressIndicatorData.key
- All per-class kDefault static-const members - replaced by top-level kDefault-prefixed constants (e.g. MaterialAlertDialogData.kDefaultScrollable is now kDefaultMaterialAlertDialogScrollable)

## [1.1.0] - 2026-05-31
### Changed
- Use the new CupertinoMenuAnchor instead of (deprecated) PullDownButton
- Migrate example android to AGP 9.0.0

### Fixed
- \[#1\] Fix platform assets pruning leaks + add regression tests

## 1.0.5 - 2026-03-03
### Changed
- (Cupertino) Add a minimum length assertion to the items for MenuPicker

### Fixed
- (Material) remove unnecessary assertion from ExpansionTile

## 1.0.4 - 2026-02-26
### Removed
- CupertinoTabController from PlatformTabScaffold data. This causes issues with an external tab-management solution like GoRouter

## 1.0.3 - 2026-02-26
### Fixed
- \[iOS\] navigation shell not switching when rebuilt with a different index

## 1.0.2 - 2026-02-20
### Fixed
- common-level specification do not override platform-level specs for PlatformApp

## 1.0.1 - 2026-02-20
### Changed
- Use the new material\_ui and cupertino\_ui packages instead

## 1.0.0 - 2026-02-19
### Added
- usage with GoRouter example

### Changed
- rename TabDestinationData -> TabDestination
- Material side of PlatformTabScaffold also handles the caching internally, preventing rebuilds when switching tabs

### Fixed
- router type not detected if not giving in specific data
- state holding by PlatformTabScaffold
- maxLines > minLines assertion error when data empty

### Removed
- PlatformTabController for simplicity
- PlatformTabScaffoldOriginal impl

## 0.1.0 - 2026-02-17
### Added
- Date picker
- Time picker
- Menu picker
- A lot of new widgets (see README.md for the catalog)
- example catalog
- Documentation
- Platform Adaptive Icons legacy class
- New options to configure PlatformMenuPicker's items
- Platform check utilities

### Changed
- Much better Readme

### Fixed
- exception when something other than base child is used in platform button

### Removed
- `dense` option for any data. Full compliance with M3 atleast

## 0.0.2 - 2026-01-03
### Added
- Readme

### Changed
- example restored

## 0.0.1 - 2026-01-03
### Added
- Platform progress indicator
- Platform list tile
- Platform theme
- Platform context extensions (value, valueLazy, nullable)
- Platform checkbox
- Platform expansion list tile
- Platform radio group
- Platform search bar
- Platform segment button
- Platform slider
- Platform switch
- Platform scrollbar
- Platform text-field

[Unreleased]: https://github.com/LahaLuhem/platform_adaptive_widgets/compare/3.3.0...HEAD
[3.3.0]: https://github.com/LahaLuhem/platform_adaptive_widgets/compare/3.2.0...3.3.0
[3.2.0]: https://github.com/LahaLuhem/platform_adaptive_widgets/compare/3.1.0...3.2.0
[3.1.0]: https://github.com/LahaLuhem/platform_adaptive_widgets/compare/3.0.0...3.1.0
[3.0.0]: https://github.com/LahaLuhem/platform_adaptive_widgets/compare/2.2.0...3.0.0
[2.2.0]: https://github.com/LahaLuhem/platform_adaptive_widgets/compare/2.1.2...2.2.0
[2.1.2]: https://github.com/LahaLuhem/platform_adaptive_widgets/compare/2.1.1...2.1.2
[2.1.1]: https://github.com/LahaLuhem/platform_adaptive_widgets/compare/2.1.0...2.1.1
[2.1.0]: https://github.com/LahaLuhem/platform_adaptive_widgets/compare/2.0.0...2.1.0
[2.0.0]: https://github.com/LahaLuhem/platform_adaptive_widgets/compare/1.1.0...2.0.0
[1.1.0]: https://github.com/LahaLuhem/platform_adaptive_widgets/compare/1.0.5...1.1.0
