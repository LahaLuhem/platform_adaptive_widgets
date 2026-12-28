# Costs

What a widget or a pattern adds to an app's release build. Git knows when each number was measured,
and on which versions. Rerun the table as a whole, so its rows stay comparable.

## How to measure

Build the size harness as it is and with the change, once per platform, then diff the 2 reports
with the [size report differ](../tool/README.md#size-report-differ). For a widget the harness
already has, the first build goes without it, and without anything it shares code with.

Each platform's base is what the harness keeps of the other look, and the
[size check](../.github/workflows/size-regression.yml) prints it on every run. On Android it's all
material_ui's own Cupertino, none of it this package's. Mostly:

- the text selection toolbar behind `TextField` and `SearchBar`
- the `CupertinoTheme` that `Theme` wraps around its child
- the `.adaptive` arms of `Checkbox` and `Radio`
- the page transitions `ThemeData` defaults to on iOS and macOS

The compiler can't drop any of it. `Theme` adds its `CupertinoTheme` on every platform, and the rest
only check the platform once the app runs.

## What each widget keeps of the other look

Bytes of the look a platform doesn't draw that adding the widget to the harness brings in, on top of
the base.

| Widget                            | Cupertino on Android | Material on iOS | What stays                                                                                                                     |
|-----------------------------------|----------------------|-----------------|--------------------------------------------------------------------------------------------------------------------------------|
| `PlatformSlider`                  | 10.3 KB              | 0 B             | Android: cupertino_ui's slider, which material_ui's `Slider` keeps for its `.adaptive` arm                                     |
| `PlatformTextField`               | 0 B                  | 0 B             | Nothing the search bar doesn't already keep                                                                                    |
| `PlatformSearchBar`               | 210 B                | 0 B             | Android: cupertino_ui's text selection toolbar, which material_ui's adaptive toolbar keeps                                     |
| `PlatformSingleSelectList`        | 8.9 KB               | 0 B             | cupertino_ui's radio, which material_ui's `Radio` keeps whole. The size check leaves it out                                    |
| `PlatformMultiSelectList`         | 9.0 KB               | 0 B             | cupertino_ui's checkbox, which material_ui's `Checkbox` keeps whole. The size check leaves it out                              |
| `openPlatformRawModalBottomSheet` | 0 B                  | 0 B             | Nothing. smooth_sheets, the iOS side, drops out of Android. iOS grows 132 KB, 84.8 KB of it smooth_sheets itself               |
| `PlatformButton.isBusy`           | 0 B                  | 0 B             | Nothing. The app grows 88 KB on Android and 13 KB on iOS, or under 1 KB in one that already has a `.debounced` action          |
| `PlatformBarAction.debounced`     | 0 B                  | 0 B             | Nothing. The app grows 92 KB on Android, 70 KB of it M3's loading indicator and the shapes it morphs between, and 16 KB on iOS |
| `PlatformLoadingIndicator`        | 0 B                  | 0 B             | Nothing. The app grows 90 KB on Android and 9 KB on iOS, or 6 KB and 1 KB in an app that already has a `.debounced` action     |
| `PlatformActionTile`              | 0 B                  | 0 B             | Nothing                                                                                                                        |
| `PlatformBottomActions`           | 0 B                  | 0 B             | Nothing. A `.debounced` button costs what a bar's does, and an app with both pays for it once                                  |

The iOS base is material_ui's bundled shaders and icon font, and the `TimeOfDay` the time picker
takes.

## Patterns

<a id="both-looks-in-one-call"></a>

### Both looks handed to one call

A value selector (`platformValue` and co), `PlatformWidget`, or any helper taking both looks. **The
losing look stays in the release build.** With a date picker per look, the code kept of the look the
platform doesn't draw:

| Shape                                   | Android, Cupertino kept | iOS, Material kept |
|-----------------------------------------|-------------------------|--------------------|
| `switch (designLanguage)`               | the base                | 0 B                |
| The switch in a `Builder`               | +24 B                   | 0 B                |
| `platformValue`                         | +6.1 KB                 | 203 KB             |
| `platformLazyValue`                     | +480 B                  | 101 KB             |
| `PlatformWidget`, closures or tear-offs | +480 B                  | 101 KB             |

A closure nobody calls keeps the same 101 KB on iOS. *Probe app, per-function sizes.*

<a id="one-look-getters"></a>

### Something for one look, in an `if`

A Material date picker as a list element, and what iOS keeps of it:

| Shape                                                                 | iOS keeps                                           |
|-----------------------------------------------------------------------|-----------------------------------------------------|
| `if (isMaterial)`, with `!` or `&&` too                               | Nothing                                             |
| `...switch (designLanguage)`, `const []` for the other look           | Nothing                                             |
| `final show = isMaterial;`, then `if (show)`                          | No Material, but the app grows 43 KB                |
| `if (designLanguage == .material)` or `case .material`, `else` or not | 101 KB of Material, and the app grows 450 to 540 KB |
| A getter on the value, like `designLanguage.isMaterial`               | 101 KB of Material, and the app grows 538 KB        |

On Android, `if (isCupertino)` keeps no Cupertino at all. *Probe app, per-function sizes.*

<a id="icon-per-look"></a>

### An icon per look

Each shape keeps only the platform's own icons. What it adds over a bare switch:

| Shape                                            | Release build                                                            |
|--------------------------------------------------|--------------------------------------------------------------------------|
| A static getter with the switch                  | Nothing                                                                  |
| The same, with a `const Icon` per arm            | About 40 B less per use, and a parent's rebuild skips the icon           |
| `.icon` read off that getter, for an `IconData`  | About 50 B per read                                                      |
| `context.platformIcon(...)`                      | 280 B, once per app: `IconData` and `TextStyle` compare less efficiently |
| `context.platformAdaptiveIcons.x`, an app getter | The same 280 B, and an allocation on every read                          |

The other look's `IconData` reaches the compiler's type analysis before it's dropped. A switch drops
it first. The `context` rows are Android only, the rest both platforms. *Probe app, per-function
sizes.*

<a id="design-language-pragma"></a>

### `designLanguage` without its pragma

A switch on it still drops the losing arm's own code, but not what that arm builds.

- **Android:** 29.8 KB more of the app on the size harness, 6.1 KB of it Cupertino.
- **iOS:** 885 KB more of the app, 395 KB of it Material.

<a id="runtime-override"></a>

### A look the app could switch at runtime

- **Android:** both looks stay in every release build, 42 KB more Cupertino on the size harness.
- **iOS:** not measured.

<a id="base-dispatch"></a>

### Dispatching through `PlatformWidgetBase`

Nothing. The other half goes, name and all: a subclass with a date picker per look keeps the same
code of the other look as a bare switch, and neither snapshot holds the other half's name. The size
harness agrees across all 11 package widgets. Halves taking `MaterialBuildContext` /
`CupertinoBuildContext` change no code either, since those types are gone after compiling.

Android and iOS alike. *Probe app and size harness.*

<a id="cupertino-const-defaults"></a>

### `static const` defaults in `*Data` classes that name Cupertino types

- **Android:** no code. AOT keeps them as metadata, and drops them when unused.
- **iOS:** not measured.

<a id="target-platform-shim"></a>

### `defaultTargetPlatform` through a re-exporting shim

- **Android:** nothing. Importing it directly built a byte-identical `libapp.so`.
- **iOS:** not measured.

<a id="plain-widget-read"></a>

### A default read off a plain upstream widget, instead of copied

`cursorRadius ?? const CupertinoTextField().cursorRadius`, or a menu default that calls
`const TextField().contextMenuBuilder!`. **A few hundred bytes per place**, from switching 4 places
from copy to read in the harness, with a text field, search bar and slider added.

- **Android:** +800 B, where 2 builds of the same code came out 0 B apart. About 350 B of it is the
  slider: a plain `CupertinoSlider` with no `onChanged` keeps cupertino_ui's code for a disabled
  slider.
- **iOS:** +320 B, where 2 builds of the same code came out 8 B apart. The slider is about 350 B
  here too, and the rest nets out.

In a `*Data` record's default, such a function stays in the other look's build with everything it
builds, though only its own look reads the field. **Switch its body on `designLanguage`.**

- **iOS:** the search bar's menu default took the Material kept from 7,634 to 247,724 B: `SearchBar`
  and the whole theme. Inside a switch it was back to 7,634 B. *Size harness.*
- **Android:** not measured.

<a id="const-item-field"></a>

### A one-look field on an item that can be `const`

`PlatformChoice.materialIcon`, read only in the Material arm. iOS drops it from a choice built at
runtime. But **one `const` instance of the class anywhere, even one with no icon, keeps the field on
every instance**, with all it holds. So the icon lives on a class only `PlatformChoice.icon` builds,
which can't be const.

- **iOS**, against the same app with no icon: a const choice holding `Icon(Icons.share)` kept the
  glyph and grew `app.so` by 17.9 KB. Holding `Badge(child: Icon(...))`, it kept 59,484 B of
  material_ui and grew it by 309 KB. The split kept neither, for about 1 KB of code that builds the
  set at runtime.
- **Android:** draws it, so nothing to drop.

*Probe app and a toy copy of the class.*

<a id="value-getter"></a>

### A value per look behind a static getter

Read twice in one `build`, against the same switch written at both reads.

| Shape                                                                                    | Release build                                      |
|------------------------------------------------------------------------------------------|----------------------------------------------------|
| Plain getter, switch expression                                                          | Same `build`, each read swapped for the constant   |
| With `@pragma('vm:platform-const-if', !kDebugMode)`, a switch statement or a conditional | Not one function differs                           |
| That pragma, a switch expression                                                         | Fails: "cannot evaluate to a constant"             |
| `static final`                                                                           | A load and a set-yet check per read, `build` +76 B |
| `static final` with that pragma                                                          | Not one function differs                           |
| A getter returning `platformValue(...)`                                                  | A call per read, `build` +28 B and 68 B per getter |

Android and iOS alike. The losing value was gone wherever it built, and a shape that changed the
kernel also moved unrelated framework functions by up to 4 B. *Probe app, per-function sizes.*

<a id="getter-picking-code"></a>

### Switching on your own getter

An enum getter built on `designLanguage`, switched on to pick a widget per look.

- **Plain getter:** the losing widget drops out only while the getter inlines. Under
  `vm:never-inline` its `build` and text stay, and the switch runs at runtime. Inlined, `Text.build`
  still came out 24 to 28 B bigger than with the pragma.
- **With `@pragma('vm:platform-const-if', !kDebugMode)`:** gone either way.

Android and iOS alike. *Probe app.*

<a id="closure-in-an-arm"></a>

### A closure in a `switch` arm the app never takes

The arms for a debounced bar or pinned action, which build a busy button through callbacks, in an
app that has neither. **The arm goes, but a closure in it stays,** with all it reaches.

| Shape                                                 | Android   | iOS      |
|-------------------------------------------------------|-----------|----------|
| The callbacks in the arm, one reading `this.action`   | +11,208 B | +2,284 B |
| The same, reading only the variable the arm declares  | -16 B     | +4 B     |
| In a widget of its own, taking a `DebouncedBarAction` | the base  | the base |

The 2nd is one careless edit from the 1st, so the package uses the 3rd. *Bar, pinned buttons and 3
plain ones, per-function sizes.*

<a id="button-parts"></a>

### Picking a button's icon or constructor before the call

What an app without icon buttons pays over `icon: _label == null ? null : child` at each button:

| Shape                                                           | Android | iOS     |
|-----------------------------------------------------------------|---------|---------|
| The icon and the label picked once, before the `switch`         | +3.9 KB | 0 B     |
| The constructor picked as a value, `.high => FilledButton.icon` | +32 KB  | +7.6 KB |

At the call, the compiler sees the icon is always null and drops its code. A constructor used as a
value stays whole. *Size harness.*

<a id="toasts-in-the-app"></a>

### The toasts' place in `PlatformApp`

An app that never shows a toast still pays for it:

- **iOS:** 3.8 KB.
- **Android:** nothing.

*Size harness.*

<a id="material-words-on-ios"></a>

### Material's words on iOS

`materialLocalizationsOrEnglish`, for a word cupertino_ui lacks, in an app without translations:
0.7 KB, for the 2 classes it names. No widgets, no translations.

*Size harness.*
