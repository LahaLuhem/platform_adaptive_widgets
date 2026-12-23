# APPENDIX, `platform_adaptive_widgets`

Why the package is built the way it is: decisions, rejected options and trade-offs.

Other docs link here by anchor, so keep a heading's `<a id="…">` when renaming it, or update every
link to it.

---

<a id="ai-files-symlinked"></a>

## `AGENTS.md` and `CLAUDE.md` are symlinks into `.ai/`

- **Decision:** both files live under `.ai/`. A contributor who uses a coding agent adds gitignored
  root symlinks to them (`AGENTS.md`, `CLAUDE.md`, `example/AGENTS.md`), as the README shows.
- **Why:** agents look for these files at the root, but 2 more loose Markdown files per level
  clutter the tree. Under `.ai/` they sit together, and the symlinks keep them findable for whoever
  wants that.

---

<a id="public-api-via-single-export-file"></a>

## Public API funnelled through `lib/platform_adaptive_widgets.dart`

- **Chosen:** callers import only `lib/platform_adaptive_widgets.dart`, which is all
  `export 'src/…';` lines.
- **Why:** Dart has no hard boundary inside `lib/`, so `lib/src/` is how the ecosystem says private,
  and one file shows the whole public surface.
- **Locked with `@internal`.** Anything public in `src/` that the entry file doesn't export, like
  a route helper or a row 2 widgets share, carries `@internal`. Another package that imports it
  anyway gets a warning, and so does an `export` of it here.
  [`test/guards/internal_lock.dart`](./test/guards/internal_lock.dart) fails on one that
  misses it.
- **Refactors:** moving code inside `lib/src/` is free once its export line follows. Adding an
  export is minor, removing one or changing its signature is major.
- **`show` for a file that mixes in `@internal` code,** like the base's, never `hide`: `show` names
  the public surface outright, while `hide` lets out anything added to the file later. Adding a
  `show` to an export that had none is a public-API change, since whatever it leaves out is a
  removal.

---

<a id="platform-widget-base-hierarchy"></a>

## `PlatformWidgetBase` is an abstract base, not a function or mixin

- **Chosen:** every `PlatformXxx` extends one of the 4 bases in
  [`platform_widget_base.dart`](./lib/src/foundation/platform_widget_base.dart). Their `build` is
  `@nonVirtual` and switches on `designLanguage`, so subclasses only fill in `buildMaterial` and
  `buildCupertino`.
- **Why?** Every widget has to pick its look the same way, or "app code doesn't branch on platform"
  quietly stops being true. A non-virtual `build` makes forking that a warning.
- **Public for apps, `PlatformWidgetBase` only.** An app's widget with a look per platform extends
  it and fills in the 2 halves. The keyed and builder bases stay `@internal`, since each only adds a
  field an app can declare itself.
- **Locked from outside.** The base hands its halves a `MaterialBuildContext` /
  `CupertinoBuildContext`, which only it can make, so nothing else can build a half and skip
  `designLanguage`. The package's own halves still take a plain `BuildContext` with
  `@protected @visibleForOverriding`: moving them breaks app overrides that call `super`, so it
  waits for a major. The analyzer doesn't carry those 2 over to overrides, so
  [`test/guards/look_picking.dart`](./test/guards/look_picking.dart) fails a half with neither lock.
- **Not a function:** it'd lose the widget's own type, so it can't be const or keyed, and DevTools
  shows `Builder` instead of `PlatformButton`.
- **Not a mixin:** it can't enforce `@nonVirtual` the same way.
- **4 bases, not 1 with optional fields:** each pins exactly the `widgetKey` / `child` shape its
  widgets need, and keeps the `super.widgetKey` / `super.child` shorthand.

---

<a id="sdk-widgets-not-adaptive"></a>

## Real SDK widgets, not Flutter's `.adaptive` constructors

- **Chosen:** each `PlatformXxx` builds the real Material widget on Android and the real Cupertino
  one on iOS, never `Switch.adaptive` and friends.
- **Why:** an `.adaptive` constructor bolts iOS onto a Material widget and keeps its whole parameter
  list, so plenty of params quietly do nothing on iOS. The real widget per platform keeps every
  param meaningful ([field classification](#field-classification)).

---

<a id="pairing-principles"></a>

## Pairing principles

How a `PlatformXxx` or `showPlatformXxx` pairing gets designed or fixed. Check a proposal against
all 8 before it ships.

1. **Native beats custom.** Some sides were home-made because a platform had nothing at the time.
   Once a native answer exists, it replaces the home-made one.
2. **No do-nothing params.** A param that silently does nothing on one platform never ships, flat or
   in a data record. Data saying what something *is*, like an action's kind, still stays flat when
   one platform draws it only one way. Its dartdoc says so.
3. **Shared data stays shared.** Reach for a per-platform record only when the idea really differs
   between the 2, not because the widgets underneath spell it differently.
4. **The package owns compliance.** Callers hand over the data, and the package picks what the
   guidelines want for it, or what common practice does where they're silent. Where a guideline is
   vague ("medium-to-long"), the package picks a number and says it's its own, like the menu
   picker's 250.
5. **The guidelines are the authority, first-party apps are evidence.** A pattern the HIG or M3
   allows stays valid even when Apple's or Google's own apps happen to skip it.
6. **SwiftUI is the native reference, not UIKit.** When the 2 behave differently, match SwiftUI.
   It's the modern one, and UIKit is there for older apps. Native probes still try both.
7. **Each platform's own behaviour, not parity.** Match what the platform does natively, even where
   the other one does it differently. cupertino_ui and material_ui are young and can get it wrong or
   leave it out, so they count as evidence, not the authority.
8. **Upstream's gaps get filed, not patched.** When an SDK package or a dependency gets something
   wrong or leaves it out, file it and link it from the dartdoc's known gaps. A patch here hides the
   bug from whoever can fix it, and it's one more thing to delete later. Leaning on a maintained
   package that already does the job isn't a patch. Nor is a generated value that switches back to
   upstream's once upstream gets it right, like an icon getter's mirroring.

---

<a id="destructive-look"></a>

## A delete or discard is red on both looks

Cupertino follows the HIG, which keeps an alert's Delete plain since the person asked for it. M3 has
no destructive style and keeps its error roles for error states, so Material follows common practice
([principle 4](#pairing-principles)): every delete and discard takes the error roles. A red brand's
`primary` lands on `error`'s hue, as it does for M3's own error states.

The red goes on each control's own style, which Material reads before an app's component themes, so
a theme that pins a button's or a row's colours can't take it away. A colour-scheme swap under the
control lost to any such theme. iOS's accent swap already sits where `CupertinoButton` looks first,
and puts a filled delete's label back to white, as SwiftUI draws it.

---

<a id="raw-sheet-on-smooth-sheets"></a>

## The raw sheet's iOS side runs on smooth_sheets

An iOS sheet as short as its content dims the page without pushing it back, and closes on a swipe
down or a tap above it. cupertino_ui has no route that does all of that yet:

| cupertino_ui              | Misses                                                                                                                                                                                                                                                                                                                      |
|---------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `showCupertinoModalPopup` | the swipe                                                                                                                                                                                                                                                                                                                   |
| `showCupertinoSheet`      | the dim and the tap above ([flutter/flutter#196168](https://github.com/flutter/flutter/issues/196168)), any height but a screen fraction ([flutter/flutter#169832](https://github.com/flutter/flutter/issues/169832)), a `PopScope` on a swipe ([flutter/flutter#171878](https://github.com/flutter/flutter/issues/171878)) |

smooth_sheets' `showModalSheet` with a `Sheet` does all of it, so the raw sheet leans on that
([principle 8](#pairing-principles)). Not its `showCupertinoModalSheet`, which pushes the page back
even under a short sheet, where iOS only does that at full height. Android's release build drops
smooth_sheets, and the size check counts it there.

**Exit:** back to `showCupertinoSheet` once those 3 issues are fixed.

---

<a id="debounced-bar-action"></a>

## A bar action waits only when asked, and draws its own spinner

- **Only `.debounced` waits.** Waiting on any `onPressed` future would also catch navigation, share
  and menu actions, which would spin until their screen closes. Even a `void` arrow method returns
  its push's future, so the plain constructor gets a dartdoc pointer, not an assert.
- **No caller spinner.** The bar's own meets M3's rules for its kind and colour
  ([M3 progress indicators](https://m3.material.io/components/progress-indicators/guidelines)), and
  M3's loading indicator replaces it once material_ui ships one
  ([flutter/flutter#184941](https://github.com/flutter/flutter/issues/184941)). Anything else goes
  in the per-platform raw slots. Callers can still animate it, through `.debounced`'s
  `transitionBuilder`, which only moves the bar's own content.
- **The pinned buttons share it.** `PlatformBottomAction.debounced` runs on the same code, but takes
  no `transitionBuilder`, since nothing asked for one. Its button stays enabled underneath while
  busy, since a disabled one greys its whole fill.

---

<a id="outside-label"></a>

## A label outside the field

`labelPosition: .outside` draws what each platform's guideline shows, and where a guideline is
silent, what its native SDK does ([principles 4 and 5](#pairing-principles)).

**Material: above the field, as M3's figure.** M3's text lines an
[adjacent label](https://m3.material.io/components/text-fields/guidelines#a2c6b301-66b1-412f-991a-bf9b7ad0a012)
up with the container's leading edge. Its
[figure](https://firebasestorage.googleapis.com/v0/b/design-spec/o/projects%2Fgoogle-material-3%2Fimages%2Flx32132w-15.png?alt=media)
puts the label about 4dp in, its baseline about 12dp above the box (measured, the figure isn't
quite to scale), at 12sp in On Surface, dark while the field is focused. So the package draws it
4dp in, 8dp under a `bodySmall` line box, in a steady On Surface that fades only with a disabled
field. Compose's `TextFieldLabelPosition.Above` differs on 2 counts: 4dp under the line box, and
the floating label's state colours, since it reuses that label
([type](https://github.com/androidx/androidx/blob/d246ec4ae9bba4cd43744f7abb5483c61cd34f20/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/TextFieldDefaults.kt#L2356-L2376),
[padding](https://github.com/androidx/androidx/blob/d246ec4ae9bba4cd43744f7abb5483c61cd34f20/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/internal/TextFieldImpl.kt#L439-L448),
[values](https://github.com/androidx/androidx/blob/d246ec4ae9bba4cd43744f7abb5483c61cd34f20/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/internal/TextFieldImpl.kt#L2350-L2365),
[screenshot](https://android.googlesource.com/platform/frameworks/support-golden/+/0a415c3b5d060cc51ece00616ee8d2db020e093c/compose/material3/material3/outlinedTextField_labelPositionAbove_withIcons_andPlaceholder_andSupporting_emulator.png)).
The guideline wins. material_ui has no such position.

**iOS: before the field, in its form row's prefix**, as SwiftUI's
[`LabeledContent`](https://developer.apple.com/documentation/swiftui/labeledcontent) puts it:
centred, in body text, 8pt away, on its own and in a `Form` alike. The
[HIG](https://developer.apple.com/design/human-interface-guidelines/text-fields) only says a
separate label helps, since a placeholder goes once there's text. cupertino_ui's row leaves no
gap after its prefix
([source](https://github.com/flutter/packages/blob/616eb67403d5c3b34847b2b85c79320099c8f6f8/packages/cupertino_ui/lib/src/form_row.dart#L131-L139)),
so off a section, where the package draws the bordered field itself, it adds SwiftUI's 8pt. In a
section the field's own inset leaves 7, upstream's, along with its other iOS 14 form spacing
([flutter/flutter#198327](https://github.com/flutter/flutter/issues/198327)).

**Screen readers hear it once, as the field's name.** M3 makes a field's label its
[accessibility label](https://m3.material.io/components/text-fields/accessibility#101b7337-c788-41c8-8027-7884da77bc89).
Nothing in Flutter ties a label outside a field to it, and cupertino_ui's row folds its prefix
into the field's name only by chance: through a form field's wrapper, or inside a section. So on
both platforms the visible label is hidden from screen readers, and the field carries it as its
own semantic label. Merging the 2 instead would fold a trailing button, like a password toggle,
into the field. Compose gets this for free, its label sitting in the field's merged node
([source](https://github.com/androidx/androidx/blob/d246ec4ae9bba4cd43744f7abb5483c61cd34f20/compose/foundation/foundation/src/commonMain/kotlin/androidx/compose/foundation/text/input/internal/TextFieldDecoratorModifier.kt#L546-L547)).
SwiftUI reads its label as a stop of its own, and names a text field by its placeholder alone,
which goes once there's text (read through the app's accessibility runtime, on iOS 18.5 and
26.2).

**Left upstream:** material_ui's filled field without a label is 48dp, where M3 and Compose keep
56
([flutter/flutter#198334](https://github.com/flutter/flutter/issues/198334)),
and TalkBack drops a filled field's label wherever it sits
([flutter/flutter#185266](https://github.com/flutter/flutter/issues/185266)).

The probes behind these numbers, with their pass rules, are with the research linked from
[#109](https://github.com/LahaLuhem/platform_adaptive_widgets/issues/109).

---

<a id="select-list-in-section"></a>

## A select list in a form section

In a `PlatformFormSection` a select list's rows join the section's: on iOS as SwiftUI's inline
picker does, on Android as Google's own settings group them
([principles 5 and 6](#pairing-principles)).

**iOS: rows in the section's card, the header a row above them.** Inside a section, SwiftUI's
[inline picker](https://developer.apple.com/documentation/swiftui/inlinepickerstyle) turns its
label into a row drawn like its options, which VoiceOver reads as a heading. Straight in a `Form`
the label heads a section of its own instead, in the form's header style. So off a section the
list is cupertino_ui's form section, as a `PlatformFormSection` is. Without a label, as
with [`labelsHidden()`](https://developer.apple.com/documentation/swiftui/view/labelshidden()),
there's no row. Disabled, the options grey out and the label row doesn't, but VoiceOver hears all
of them dimmed. The [HIG](https://developer.apple.com/design/human-interface-guidelines/pickers)
says nothing about it.

cupertino_ui's section draws dividers only between its own children
([source](https://github.com/flutter/packages/blob/616eb67403d5c3b34847b2b85c79320099c8f6f8/packages/cupertino_ui/lib/src/list_section.dart#L461-L466)),
so a list inside one builds the same section without its card, and cupertino_ui draws its
dividers just as the section's. The section clips its card, as cupertino_ui's list section does
and its form section doesn't
([list](https://github.com/flutter/packages/blob/616eb67403d5c3b34847b2b85c79320099c8f6f8/packages/cupertino_ui/lib/src/list_section.dart#L317),
[form](https://github.com/flutter/packages/blob/616eb67403d5c3b34847b2b85c79320099c8f6f8/packages/cupertino_ui/lib/src/form_section.dart#L153)),
since a pressed row paints a plain rectangle
([source](https://github.com/flutter/packages/blob/616eb67403d5c3b34847b2b85c79320099c8f6f8/packages/cupertino_ui/lib/src/list_tile.dart#L319-L334)).

**Android: the section header's look, at the section's 16dp.** M3 names a radio group by its
title
([accessibility](https://m3.material.io/components/radio-button/accessibility#786b2b90-c001-4eeb-98d7-a320dc31b235))
but draws none inside another group. Google's own code never nests one. A titled group is a
section of its own
([Settings](https://android.googlesource.com/platform/frameworks/base/+/008444ab4b0b846a884dcbe6de97d8d5cd4e7451/packages/SettingsLib/Spa/spa/src/com/android/settingslib/spa/widget/preference/RadioPreferences.kt#51)),
and a pick-one inside a headed section turns into a dropdown
([Dark theme](https://android.googlesource.com/platform/packages/apps/Settings/+/b4105a769c098f3a9e80f4f97487cde1118c9ffd/src/com/android/settings/display/darkmode/DarkModeSchedulePreference.kt#111)).
On Android a section is only its header, so inside one the list's title keeps that look, lined up
with the section's. Firefox and Nextcloud, the 2 surveyed apps that nest one, do the same
([Firefox](https://github.com/mozilla-firefox/firefox/blob/260512a35473da3c4aff4d6032c1c103667527db/mobile/android/fenix/app/src/main/res/xml/customization_preferences.xml#L50-L75),
[Nextcloud](https://github.com/nextcloud/android/blob/4a105838fa10a4c6445f6113569bda8d748e5c95/app/src/main/res/layout/file_details_sharing_process_fragment.xml#L19-L146)).

**Screen readers:** inside a section the title is a heading a level under the section's, and
names the list's node, so the radio group carries its title as M3 asks.

The probes and the survey, with their pass rules, are with the research linked from
[#109](https://github.com/LahaLuhem/platform_adaptive_widgets/issues/109).

---

<a id="motion-on-flutter"></a>

## Motion runs on Flutter's own animation API

Motion uses `AnimationController`, with first-party values: material_ui's `Springs`, `Durations`
and `Easing` for M3, `SpringDescription.withDurationAndBounce` for SwiftUI's springs.

[motor](https://pub.dev/packages/motor) 2.0 was tried on the form section's rows. Its presets match
those sources, but it saved next to nothing:

- Its springs take no tolerance, so stopping as Compose does needs a `Motion` of our own.
- A curve turned back halfway replays its whole length.
- It adds motor, clock and fixed_ticker to every app.

**Exit:** motor, once a spec needs what only it does: steps or keyframes across properties, or speed
kept when a moving `Offset` or `Size` changes target.

---

<a id="field-classification"></a>

## Field classification: functional vs visual

Every parameter of a `PlatformXxx` or `showPlatformXxx` falls in one of 3 buckets, which decide
where it lives and whether one look can override it.

### Buckets

- **Functional**: what should never differ by platform, since the promise is the same behaviour in a
  different look.
  - Identity / control: `widgetKey`, `key`, `focusNode`, `controller`, `undoController`,
    `scrollController`, `restorationId`, `groupId`.
  - Callbacks: `onPressed`, `onChanged`, `onTap`, `onFocusChange`, `onSubmitted`,
    `onEditingComplete`, `onLongPress`.
  - State-gating: `isEnabled`, `enabled`, `readOnly`, `autofocus`.
  - Input data: `value`, `child`, `placeholder`, `text`.
  - Behavioral tuning: `autocorrect`, `dragStartBehavior`, `maxLines`, `maxLength`,
    `keyboardType`, `textInputAction`, `textCapitalization`.
- **Visual, shared across platforms**: a look both underlying widgets have, maybe under another name
  or type ([mappings](#cross-platform-field-mappings)), like `activeThumbColor`, `padding` or
  `cursorColor`. Each look can override it.
- **Platform-only**: a concept, visual or functional, that only one platform's widget has, like
  Material's `ButtonStyle` or `CupertinoProgressIndicatorData.animating`. With nothing to keep in
  sync, it goes on that platform's record. So does a setting both widgets take but only one OS's
  keyboard reads, like a text field's `keyboardAppearance` on iOS
  ([principle 2](#pairing-principles)). An item passed in a set, like a `PlatformChoice`, has no
  record, since one per item would bloat every row. Its platform-only field sits flat on it, named
  for its platform: `materialIcon`.

### Where each bucket lives

| Bucket         | Lives on                                                                                                                                 | Override possible?                                |
|----------------|------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------|
| Functional     | `PlatformXxx` widget, flat `const` constructor param                                                                                     | No, single source of truth                        |
| Visual, shared | `PlatformXxx` widget (flat default) **and** private `_PlatformXxxData` abstract base inherited by `MaterialXxxData` / `CupertinoXxxData` | Yes, per-platform record overrides widget default |
| Platform-only  | `MaterialXxxData` or `CupertinoXxxData` (whichever platform exposes the concept)                                                         | N/A, only one place to set it                     |

Build-method resolution:

- **Functional**: `this.field` directly.
- **Shared visual**: `materialXxxData.field ?? this.field` on Material branch,
  `cupertinoXxxData.field ?? this.field` on Cupertino branch.
- **Platform-only visual**: read only on its own branch.

### Why this shape

- **Functional flat on the widget,** so `PlatformSwitch(value: …, onChanged: …)` reads like any
  Flutter widget, and no action can travel through a record.
- **Shared visual flat and overridable:** set once, and reach for a record only to differ per look.
- **A private `_PlatformXxxData` base** lets the records inherit the shared fields through
  `super.x`, which the compiler checks. The parity guard checks the rest
  ([enforcement](#parity-guard)). Callers never see it.

### Rule of thumb for new fields

1. Do both underlying widgets have it, and both act on it?
   - **No** → platform-only, on that platform's record. Skip to 3.
   - **Yes** → go on to 2.
2. Could its value reasonably differ by platform on one screen?
   - **No** → functional, flat on the widget.
   - **Yes** → shared visual, on the `_PlatformXxxData` base and flat on the widget.
3. **Don't unify look-alikes.** If `MaterialFoo.color` fills and `CupertinoFoo.tint` borders,
   they're 2 platform-only fields.

<a id="callback-nullability"></a>

### Callback nullability

- **Essential callbacks**, without which the widget means nothing (`PlatformSwitch.onChanged`), are
  `required` and non-null.
- **Callbacks that only observe** (`onFocusChange`, `onHover`) are nullable.

**Never** disable by nulling a callback. `isEnabled` is the only switch, and the package nulls the
upstream callback itself.

On Cupertino, a `null` callback isn't always enough. Some cupertino_ui widgets never tell VoiceOver
they're disabled, so `DisabledSemantics` adds that half, which stays right once upstream catches up.
The disabled look stays each widget's own: where cupertino_ui draws none (the list tile), a
stand-in would double up once upstream draws one. `PlatformActionTile` does grey its label, since it
picks that colour anyway.
[`disabled_state_test.dart`](./test/widget_tests/disabled_state_test.dart) checks both halves on
every disable path, and its canaries go red when upstream closes a gap.

That departs from Flutter's `onChanged: null` convention on purpose: "no callback" never reads as
"disabled". For a display-only look, use another widget, like `Text` over a `PlatformButton` with a
no-op.

### Carve-outs

- **A callback tied to one visual field** (`onActiveThumbImageError` for `activeThumbImage`) follows
  that field's bucket.
- **Emphasis and action kind** (`PlatformButton.emphasis`, `.actionKind`) change the look, yet live
  flat on the widget with no per-platform override, like functional fields. Both platforms read the
  one value, so a button can't rank differently on each, or turn destructive on one only.
- **Bar content is shared as data, raw widgets per platform.** `PlatformAppBar.actions` and
  `.primaryAction` take `PlatformBarAction`s, which the bar builds into each platform's own button.
  A raw widget goes only in a per-platform slot (`MaterialAppBarData.leading` and `.actions`,
  `CupertinoNavigationBarData.leading` and `.trailing`), replacing that side's own. The leading has
  no shared slot, since both bars fill it themselves: back, close, Cancel or the drawer button.
- **`showPlatformXxx` helpers** follow the same rule.
- **A whole feature one platform disallows** is platform-only too. `MaterialTabScaffoldData.appBar`
  exists because Material allows a top bar above tabs, while iOS gives each tab its own navigation
  bar and `CupertinoTabScaffold` has no slot for one. The bottom bar is the package's own, so
  neither record exposes it.

### What this rules out

- A public `PlatformXxxData` class.
- A functional field both platforms have, on a record. Only a platform-only one goes there, like
  `MaterialProgressIndicatorData.value`.
- Passing an upstream widget or settings blob straight through, like a raw `InputDecoration`. The
  widget owns its API, one field at a time.

<a id="parity-guard"></a>

### Enforcement: the data ↔ widget parity guard

What the compiler doesn't check,
[`test/guards/data_widget_parity.dart`](./test/guards/data_widget_parity.dart) does on every PR. For
each widget with a `_PlatformXxxData` base:

1. **Field-set parity**: every base field is flat on the widget too. One without a flat twin
   compiles, yet can't be set.
2. **Build wiring**: every base field merges as `materialXxxData.field ?? field` in `buildMaterial`
   and `cupertinoXxxData.field ?? field` in `buildCupertino`. A missed one compiles and silently
   drops the override.
3. **Every record field is read** somewhere in `lib/src/`, for every record. An unread one drops
   what the caller set. Deprecated fields are skipped.
4. **Finds a base**, so a future analyzer-AST change or a file move can't quietly
   reduce 1 and 2 to a vacuous pass.
5. **Finds fields on every base**, since a new way of declaring them hides them all: the move to
   primary constructors did, and 1 and 2 passed on nothing until this one.

They catch mechanical drift. Which bucket a field belongs in stays a judgement call.

---

<a id="cross-platform-field-mappings"></a>

## Cross-platform field mappings

Fields whose name or type differs from the upstream parameter they feed, like `activeThumbColor` ↔
`thumbColor`, or a `Color?` fed to Cupertino's non-null `Color`.

| Widget                  | Package field                | Material maps to                                                       | Cupertino maps to                                                                                  | Notes                                                                                                                                                                                |
|-------------------------|------------------------------|------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `PlatformSwitch`        | `activeThumbColor`           | `Switch.activeThumbColor`                                              | `CupertinoSwitch.thumbColor`                                                                       | Cupertino's `thumbColor` represents the active-state thumb color (no inactive equivalent on Cupertino's single-thumb design). The package's `active` prefix disambiguates.           |
| `PlatformSwitch`        | `mouseCursor`                | `Switch.mouseCursor` (`MouseCursor?`)                                  | `CupertinoSwitch.mouseCursor` (`WidgetStateProperty<MouseCursor>?`)                                | Package unifies as `WidgetStateProperty<MouseCursor>?`. Material branch resolves to a single `MouseCursor` via `.resolve({.selected, .hovered, .focused, .disabled})` at build time. |
| `PlatformSlider`        | `thumbColor`                 | `Slider.thumbColor` (`Color?`)                                         | `CupertinoSlider.thumbColor` (`Color`, non-null, default `CupertinoColors.white`)                  | `Color?`. Material passes it through, keeping the theme's. Cupertino falls back to `kDefaultCupertinoSliderThumbColor`.                                                              |
| `PlatformProgressBar`   | `height`                     | `LinearProgressIndicator.minHeight` (`double?`)                        | `CupertinoLinearActivityIndicator.height` (`double`, non-null, default `4.5`)                      | Package exposes `double?`. Material passes through (theme fallback intact when null). Cupertino branch substitutes `kDefaultCupertinoProgressBarHeight` when null.                   |
| `PlatformListTile`      | `title`                      | `ListTile.title` (`Widget?`)                                           | `CupertinoListTile.title` (`Widget`, required non-null)                                            | Required, as Cupertino needs one.                                                                                                                                                    |
| `PlatformListTile`      | `leadingWidth`               | `ListTile.minLeadingWidth` (`double?`)                                 | `CupertinoListTile.leadingSize` (`double`, non-null, default `28.0` for base / `30.0` for notched) | `double?`. Material passes it through. Cupertino falls back to `kDefaultCupertinoListTileLeadingSize`, or `kDefaultCupertinoNotchedListTileLeadingSize` when notched.                |
| `PlatformListTile`      | `color`                      | `ListTile.tileColor` (`Color?`)                                        | `CupertinoListTile.backgroundColor` (`Color?`)                                                     | Same `Color?` nullability on both, differ only by parameter name. Package's `color` chosen for brevity.                                                                              |
| `PlatformListTile`      | `padding`                    | `ListTile.contentPadding` (`EdgeInsetsGeometry?`)                      | `CupertinoListTile.padding` (`EdgeInsetsGeometry?`)                                                | Same `EdgeInsetsGeometry?` nullability on both, differ only by parameter name.                                                                                                       |
| `PlatformExpansionTile` | `child`                      | `ExpansionTile.children` (`List<Widget>`, default `<Widget>[]`)        | `CupertinoExpansionTile.child` (`Widget`, required non-null)                                       | One required `child`, as Cupertino needs. Material wraps it as `[child]`.                                                                                                            |
| `PlatformSearchBar`     | `hintText`                   | `SearchBar.hintText` (`String?`)                                       | `CupertinoSearchTextField.placeholder` (`String?`)                                                 | Same `String?` nullability on both, differ only by parameter name. Package's `hintText` chosen to mirror Material's term and the package's own `PlatformTextField.hintText`.         |
| `PlatformSearchBar`     | `leading`                    | `SearchBar.leading` (`Widget?`)                                        | `CupertinoSearchTextField.prefixIcon` (`Widget`, non-null, default `Icon(CupertinoIcons.search)`)  | Package exposes `Widget?`. Material passes through. Cupertino branch substitutes `kDefaultCupertinoSearchBarLeading` when null.                                                      |
| `PlatformSearchBar`     | `autoFocus`                  | `SearchBar.autoFocus` (`bool`, default `false`)                        | `CupertinoSearchTextField.autofocus` (`bool`, default `false`). Note lower-`f`                     | Same `bool` default `false` on both, differ only by `F`/`f` case. Package picks Material's `autoFocus` (camelCase) as the canonical spelling.                                        |
| `PlatformSearchBar`     | `isEnabled`                  | `SearchBar.enabled` (`bool`, default `true`)                           | `CupertinoSearchTextField.enabled` (`bool?`, `null` means enabled)                                 | Package collapses both to a single non-null `bool` named `isEnabled` per the package convention (see `#callback-nullability`). Cupertino's tri-state is reduced to the same boolean. |
| `PlatformTextField`     | `hintText`                   | `TextField.decoration.hintText` (`String?` inside `InputDecoration`)   | `CupertinoTextField.placeholder` (`String?`, top-level)                                            | A placeholder in Cupertino's record wins.                                                                                                                                            |
| `PlatformTextField`     | `prefix`                     | `TextField.decoration.prefixIcon` (`Widget?` inside `InputDecoration`) | `CupertinoTextField.prefix` (`Widget?`, top-level, visibility via `prefixMode`)                    | Material's `prefixIcon`, which always shows, not `prefix`, which waits for focus. A prefix in Cupertino's record wins.                                                               |
| `PlatformTextField`     | `suffix`                     | `TextField.decoration.suffixIcon` (`Widget?` inside `InputDecoration`) | `CupertinoTextField.suffix` (`Widget?`, top-level, visibility via `suffixMode`)                    | Symmetric to `prefix`: maps to Material's `suffixIcon`.                                                                                                                              |
| `PlatformTextField`     | `isEnabled`                  | `TextField.enabled` (`bool?`, `null` means enabled)                    | `CupertinoTextField.enabled` (`bool`, default `true`)                                              | Package collapses both to a single non-null `bool` named `isEnabled` per the package convention. Material's nullable accepts the non-null `bool` straight through.                   |
| `PlatformTextField`     | `cursorRadius`               | `TextField.cursorRadius` (`Radius?`)                                   | `CupertinoTextField.cursorRadius` (`Radius`, non-null, default `Radius.circular(2)`)               | Package exposes `Radius?`, `null` by default. Material passes it through, which leaves the cursor square. Cupertino reads `const CupertinoTextField().cursorRadius` when null.       |
| `PlatformTextField`     | `cursorOpacityAnimates`      | `TextField.cursorOpacityAnimates` (`bool?`)                            | `CupertinoTextField.cursorOpacityAnimates` (`bool`, non-null, default `true`)                      | Package exposes `bool?`, `null` by default. Material passes it through, which blinks. Cupertino reads `const CupertinoTextField().cursorOpacityAnimates` when null.                  |
| `PlatformTextField`     | `label`                      | `TextField.decoration.labelText` (`String?` in `InputDecoration`)      | `CupertinoTextField.placeholder` (`String?`)                                                       | Optional until the next major. Cupertino shows it as the placeholder unless there's a `hintText`, and names the field with it.                                                       |
| `PlatformTextField`     | `labelPosition`              | `decoration.labelText` inside, a label above the field outside         | the placeholder inside, `CupertinoFormRow.prefix` outside                                          | Outside takes a `label`. An expanding field sits in no row on Cupertino, so it can't put one there. [Why](#outside-label).                                                           |
| `PlatformTextField`     | `validity`                   | `TextField.decoration.errorText` (`String?`)                           | `CupertinoFormRow.error` (`Widget?`)                                                               | An invalid one's message, while enabled. Once one's passed, Material keeps a line for it. Cupertino keeps the field in its row either way, so an error doesn't rebuild it.           |
| `PlatformTextFormField` | `label`                      | `TextFormField.decoration.labelText` (`String?` in `InputDecoration`)  | `CupertinoTextFormFieldRow.placeholder` (`String?`)                                                | Required. Cupertino shows it as the placeholder unless there's a `hintText`, and always names the row with it, since the placeholder stops naming a filled field.                    |
| `PlatformTextFormField` | `labelPosition`              | `decoration.labelText` inside, a label above the field outside         | the placeholder inside, `CupertinoTextFormFieldRow.prefix` outside                                 | [Why](#outside-label).                                                                                                                                                               |
| `PlatformTextFormField` | `hintText`                   | `TextFormField.decoration.hintText` (`String?` in `InputDecoration`)   | `CupertinoTextFormFieldRow.placeholder` (`String?`)                                                | On Cupertino it takes the label's place as the placeholder.                                                                                                                          |
| `PlatformTextFormField` | `isEnabled`                  | `TextFormField.enabled` (`bool?`, `null` means enabled)                | `CupertinoTextFormFieldRow.enabled` (`bool?`, `null` means enabled)                                | One non-null `bool`. While it's false, neither look gets the validator, since Flutter's `Form` validates a disabled field anyway.                                                    |
| `PlatformTextFormField` | `enableInteractiveSelection` | `TextFormField.enableInteractiveSelection` (`bool?`)                   | `CupertinoTextFormFieldRow.enableInteractiveSelection` (`bool`, default `true`)                    | Package exposes `bool?`. Material passes it through, Cupertino substitutes `true` when null.                                                                                         |

### When to add an entry

Every field whose name or type differs from upstream's gets a row, and its dartdoc says what it maps
to, naming the conversion where the type differs.

### Choosing the unified surface

When the 2 underlying parameters diverge:

- **Names differ:** take the clearer one. `activeThumbColor` beats `thumbColor`, which leaves
  "active or inactive?" open.
- **Types differ:** take the looser one, so neither side loses anything. Material `Color?` and
  Cupertino `Color` make `Color?`, Cupertino filling in its own default
  ([left-out fields](#left-out-fields)). `MouseCursor?` and `WidgetStateProperty<MouseCursor>?` make
  the latter, resolved on Material.
- A third name only when both are bad.
- Same name and type on both, no row.

### Why centralise

The dartdoc serves callers. The table serves the maintainer: when an SDK update renames a parameter,
it lists the mappings that could break.

<a id="left-out-fields"></a>

### What a left-out field sends

A wrapper passes every argument, so the package decides what a left-out field becomes, and it picks
upstream's: the type, the default and what `null` means. A plain widget then acts like the plain
upstream one. Where the 2 platforms' defaults disagree (`cursorRadius`), the field is nullable and
`null` gets each side its own.

Where upstream's default is a private function, like a text field's menu builder, the field defaults
to a hand-over that calls the plain widget's own, `const TextField().contextMenuBuilder!(…)`, so
`null` still turns the menu off. It switches on `designLanguage`, so the other look's builder drops
out
([AOT pruning](#aot-pruning-rules)).

A record defaults to its `const` empty one, never `null`, so a left-out record and a left-out field
send the same thing.

A field that does better than upstream, say by reading a theme upstream skips, is a change of its
own, with its reason on the guard's list.

**Enforcement:** the [upstream-default guard](./test/guards/upstream_defaults.dart) traces each
value sent to an optional material_ui or cupertino_ui parameter back to the field's default, and
fails where it isn't upstream's, unless it's on the list of the package's own picks with its reason.
CI resolves the newest upstream, so a copy goes red as soon as upstream moves. Values built in code,
like a closure or a widget, aren't checked. It also fails a record parameter that can be null.

---

<a id="src-layout"></a>

## A folder per widget, `internal/` for the rest

- **Chosen:** each category (`dialogs/`, `interaction/`, `layout/`, `painting/`) holds a folder per
  widget, named without `platform_`, with the widget, its records and the types only its API takes.
  A public type several widgets take sits at the category's root, like
  `dialogs/platform_action_kind.dart`. Every file the barrel doesn't export sits in its category's
  `internal/`, one per category even for a helper one widget uses. The base classes sit in
  `foundation/`. Tests and snippets mirror these paths exactly.
- **Why?** A record ships and breaks with its widget, so they share a folder, and a file's folder
  says whether it's public. The internal-lock guard fails a file whose folder and export disagree.
- **Rules out:** a new category for a one-off widget. Pick the closest one, or ask first.

---

<a id="android-ios-only"></a>

## Cupertino on iOS and macOS, Material everywhere else

- **Chosen:** [`designLanguage`](./lib/src/utils/design_language.dart) makes the call, and a guard
  fails anything else in `lib/src/` typed `TargetPlatform`, whatever reads it. On the web it goes by
  the browser's OS.
- **Why?** It's the split Flutter's own `.adaptive` widgets use. Cupertino is opt-in, so a platform
  Flutter adds later gets Material until someone moves it.
- **No runtime override.** One the app could set keeps both looks in every release build
  ([cost](./doc/costs.md#runtime-override)). Debug builds already have Flutter's
  `debugDefaultTargetPlatformOverride` for previews.
- **No `platforms:` block** in `pubspec.yaml`, so pub.dev reads support off the code, which is every
  platform. A block would only take some away.
- **A third look** (`macos_ui`, `fluent_ui`) is a new enum value, and the compiler lists every
  switch that needs an arm.

---

<a id="aot-pruning-rules"></a>

## AOT pruning: which patterns prune, which leak

Release builds should carry only the look they show. `designLanguage` has the same
`@pragma('vm:platform-const-if', !kDebugMode)` as `defaultTargetPlatform`, so AOT folds it to a
constant before working out what the app can reach. It's a getter, since a field would keep its
first read and debug builds would stop following `debugDefaultTargetPlatformOverride`. Whether the
other arm drops out depends on the dispatch's shape:

| Pattern                                                                            | Prunes? | Why                                                                                                                                                                                                                                            |
|------------------------------------------------------------------------------------|---------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Inline `switch (designLanguage)`, one look per case                                | ✓       | The other arm goes, and so does everything only it builds ([cost](./doc/costs.md#design-language-pragma) if it didn't fold).                                                                                                                   |
| A `_` arm, `\|\|`, `when`, `==` or `if-case` on `designLanguage`                   | ✗       | AOT can't fold that shape early, so what the other arm builds stays. The AST lint fails it in `lib/src/`.                                                                                                                                      |
| `isMaterial` / `isCupertino`, read right in an `if`                                | ✓       | They carry the same pragma, so the `if` folds ([cost](./doc/costs.md#one-look-getters)). A getter on the value, like `designLanguage.isMaterial`, can't take the pragma, so the package ships none.                                            |
| `PlatformWidgetBase.build` calling `buildMaterial` / `buildCupertino`              | ✓       | The base's switch folds, and the other half goes, name and all ([cost](./doc/costs.md#base-dispatch)).                                                                                                                                         |
| Value selectors (`platformValue` and co)                                           | ✗       | Both values are built at the call site, before the selector picks one ([cost](./doc/costs.md#both-looks-in-one-call)).                                                                                                                         |
| A closure or tear-off passed as an argument (`PlatformWidget`, the lazy selectors) | ✗       | The tree-shaker counts every closure and tear-off as run, even one nothing calls ([source](https://github.com/dart-lang/sdk/blob/fa8c1270c374c1346931583a17c3b7f278d3822d/pkg/vm/lib/transformations/type_flow/summary_collector.dart#L1897)). |
| A function in a `*Data` record's default                                           | ✗       | The record's constant keeps it, and all it builds, though only one look reads the field. Its body switches on `designLanguage` ([cost](./doc/costs.md#plain-widget-read)).                                                                     |
| A one-look field on an item that can be `const`                                    | ✗       | One const instance of the class keeps the field, and all it holds, on every instance ([cost](./doc/costs.md#const-item-field)).                                                                                                                |

### Internal rules the package follows

1. **`showPlatformXxx` functions switch on `designLanguage` first**, and each arm calls an internal
   helper for one look, so the other helper is unreachable.
2. **Widgets dispatch through [`PlatformWidgetBase`](#platform-widget-base-hierarchy).**
3. **`static const` defaults naming Cupertino types don't leak.** AOT keeps them as metadata and
   drops them when unused ([measured](./doc/costs.md#cupertino-const-defaults)).
4. **A one-look value on an item lives on a class no constant can be an instance of**, like the one
   `PlatformChoice.icon` builds.

### Why the both-looks helpers are deprecated

`platformValue` and co, `PlatformWidget` and `PlatformWidgetBuilder` take both looks, so they never
prune. A switch is just as short, and a `PlatformWidgetBase` subclass covers a reused widget
([how](./doc/design_language.md)).

`context.platformIcon` keeps only the platform's own icon, but passing both still costs a little
code ([measured](./doc/costs.md#icon-per-look)). `PlatformAdaptiveIcons`, the holder behind
`context.platformAdaptiveIcons`, also clashes with material_ui's class of the same name. Static
getters that switch on `designLanguage` replace both, and an app that wants the old shape can write
the extension itself.

### Why the `targetPlatform` shim was removed (v2.0.0 breaking change)

It re-exported `defaultTargetPlatform`, which costs nothing used directly
([measured](./doc/costs.md#target-platform-shim)). Its `isAndroid` / `isIOS` gave way to
[`designLanguage`](#android-ios-only), since apps branch on the look, and `isIOS` picked the wrong
one on macOS.

### Enforcement: regression guards on every PR

1. **AST lint**, [`test/guards/aot_pruning.dart`](./test/guards/aot_pruning.dart): fails a call in
   `lib/src/` that hands both a `material*` and a `cupertino*` argument (records aside), and any
   read of `designLanguage` but a switch with one look per case.
2. **Size benchmark**, [`tool/check_size_regression.dart`](./tool/check_size_regression.dart) over
   [`tool/size_harness/`](./tool/size_harness/): builds for Android and iOS, and fails once either
   keeps more of the other look than its budget, or a single one of its icons. The harness covers
   every dispatch shape, so a leak the lint misses still trips it. Icons come from the build's
   `recorded_uses.json`, the `IconData` constants Flutter's icon tree shaker keeps.

Raise a budget only when an SDK update grows the baseline, never to quiet a leak. A file an upstream
widget drags in, like the Cupertino `.adaptive` arms of material_ui's `Radio` and `Checkbox`, goes
in that build's excluded files, with the widget named beside it.

---

<a id="two-entry-point-example"></a>

## Entry points in `example/`: `main.dart` and `main_go_router.dart`

- **Chosen:** the example has 2 entry points. [`main.dart`](./example/lib/main.dart) boots
  `PlatformApp`, and `PlatformTabScaffold` owns the tab.
  [`main_go_router.dart`](./example/lib/main_go_router.dart) boots `PlatformApp.router`, and
  go_router's `StatefulNavigationShell` owns it.
- **Why?** Both constructors are public API and navigate differently, so one entry point would leave
  one untried.
- **Shared:** everything under `features/`. Only the bootstrap and `app/router/` differ, and
  [`AppArgs.isUsingGoRouter`](./example/lib/features/core/data/models/app_args.dart) says which
  runs.
- **Checking a change:** anything touching `PlatformApp`, `PlatformTabScaffold` or navigation runs
  both, on Android and iOS.
