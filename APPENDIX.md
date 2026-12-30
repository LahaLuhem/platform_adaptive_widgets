# APPENDIX, `platform_adaptive_widgets`

Why the package is built the way it is: decisions, rejected options and trade-offs.

Code comments link here by anchor and nothing checks those, so keep a heading's `<a id="…">` when
you rename it.

---

<a id="ai-files-symlinked"></a>

## `AGENTS.md` and `CLAUDE.md` are symlinks into `.ai/`

- **Decision:** both live under `.ai/`. Whoever uses a coding agent adds gitignored root symlinks,
  as the README shows.
- **Why:** agents look for them at the root, where 2 loose files per level clutter the tree.
- **`CLAUDE.md` imports `AGENTS.md`,** since Claude Code
  [reads only the first](https://code.claude.com/docs/en/memory#agents-md) when both are there.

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

- **Chosen:** every `PlatformXxx` widget extends one of the 4 bases in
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
all 9 before it ships.

1. **Native beats custom.** Some sides were home-made because a platform had nothing at the time.
   Once a native answer exists, it replaces the home-made one.
2. **No do-nothing params.** A param that silently does nothing on one platform never ships, flat or
   in a data record. Data saying what something *is*, like an action's kind, still stays flat when
   one platform draws it only one way. Its dartdoc says so.
3. **Shared data stays shared.** Reach for a per-platform record only when the idea really differs
   between the 2, not because the widgets underneath spell it differently.
4. **The package owns compliance.** Callers hand over the data, and the package picks what the
   guidelines want for it.
5. **The guidelines decide, the rest only fills their gaps.** M3 and the HIG come first, specs,
   accessibility pages and figures included. Where they leave room, the next source that answers:
   1. The platform's own SDK, Compose or SwiftUI, where most of Apple's spec lives anyway.
   2. System apps, then other first-party ones.
   3. Popular public apps.
   4. The package's own pick, said as such, like the menu picker's 250 for "medium-to-long".

   An SDK or app that skips something is no argument against a guideline.
6. **SwiftUI is the native reference, not UIKit,** which is there for older apps. Native probes
   still try both.
7. **Each platform's own behaviour, not parity.** Match what the platform does natively, even where
   the other one does it differently. cupertino_ui and material_ui are young and can get it wrong or
   leave it out, so they count as evidence, not the authority.
8. **Upstream's gaps get filed, not patched.** When an SDK package or a dependency gets something
   wrong or leaves it out, file it and link it from the dartdoc's known gaps. A patch here hides the
   bug from whoever can fix it, and it's one more thing to delete later. Leaning on a maintained
   package that already does the job isn't a patch. Nor is anything that stays right once upstream
   is fixed, like an icon getter's mirroring or a plain text field's empty decoration.
9. **Required when a guideline or upstream requires it, optional otherwise.** Complying should be
   easy, not boilerplate. M3 and Apple both want a label on a spinner, so skipping it takes a
   `null`, which says the page already names what's loading.

---

<a id="destructive-look"></a>

## A delete or discard is red on both looks

Cupertino follows the HIG, which keeps an alert's Delete plain since the person asked for it. M3 has
no destructive style and keeps its error roles for error states, so Material follows common practice
([principle 5](#pairing-principles)): every delete and discard takes the error roles. A red brand's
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

- **Only `.debounced` waits.** Waiting on every `onPressed` future would catch navigation too, and
  spin until that screen closes. Even a `void` arrow method returns its push's future, so the plain
  constructor gets a dartdoc pointer, not an assert.
- **No caller spinner.** M3
  [recommends](https://m3.material.io/components/loading-indicator/overview) its loading indicator
  over a circle, though it
  [allows both](https://m3.material.io/components/progress-indicators/guidelines) in a button.
  Anything else goes in the per-platform raw slots.
- **It matches the button's icon,** 24 at the least. M3's default of 48 is for a page: the one
  button M3 [shows it in](https://m3.material.io/components/loading-indicator/guidelines) is 96
  tall, ours are 40. No param, since a button theme's `iconSize` already does it.
- **It keeps the keyboard's focus.** A button that turns off hands it back to the one before, so a
  2nd Enter on a busy Save could run Delete. On Material,
  [Flutter's mode for remotes](https://api.flutter.dev/flutter/widgets/NavigationMode.html) keeps it
  there. On iOS the button stays on underneath.
- **The pinned buttons wait the same way,** minus `transitionBuilder`, which nothing asked for. Each
  is a [`PlatformButton`](#busy-button), so on iOS a busy one keeps its label.

---

<a id="busy-button"></a>

## The app says when a button is busy

- **It's a flag, not a wait on the tap.** A tap may open a confirm dialog before any work runs, and
  some work starts without a tap, like a sign-in on launch.
- **The spinner goes where the platform has it.** iOS
  [keeps the label](https://developer.apple.com/design/human-interface-guidelines/buttons#iOS-iPadOS),
  so a text button gets wider. Material swaps the text and keeps the width. With an icon, both swap
  that.
- **It turns off once the spinner shows,** not at the tap. Turning off costs a Material button its
  hover and the keyboard's focus, too much for quick work.
- **It isn't back on while a finger's on it,** or that press would end as a tap and run the work
  again.
- **Off, but not grey.** Material's button never hears that it's off, so an app's own colours stay
  too. iOS's stays on underneath, and still fades under a press. One the app turned off as well is
  grey, as in UIKit.
- **A tap on it stays with it.** In a row that takes taps, an impatient 2nd one would open the row.
- **An app that's never busy ships no spinner,** since only the end of the wait makes one. Made in
  `build`, it would be in every app.

---

<a id="short-wait"></a>

## A short wait has a spinner of its own

- **M3 picks by the wait,** with the line at 5 seconds, and only the app knows what to expect. The
  HIG only asks whether the end is known, so iOS draws the same spinner for both.
- **It waits out the first 200 ms,** which M3 wants empty. One that replaces a spinner on screen
  doesn't, or a load in 2 stages would blink. It's a `Timer`, since an animation is over at once
  with animations off.
- **The app picks 1 of 3 sizes.** M3 has a range, SwiftUI has 3, and neither goes by the window.
  `.medium` sends Material `null`, so a `LoadingIndicatorTheme` still changes it.
- **It keeps its size in a parent that forces one,** like a grid tile. Material's own spinner and
  the iOS backing would both fill it.
- **The label is required, and can be null** ([principle 9](#pairing-principles)). Flutter's spinner
  role does nothing on a phone, so a screen reader skips one without a label. Next to text that says
  it already, a label gets read twice.
- **Over content it brings a backing.** M3 asks for its container. iOS has none, so it gets a
  [standard material](https://developer.apple.com/design/human-interface-guidelines/materials#Standard-materials)
  and a label colour, as the HIG wants. The spinner's own grey is under 3:1 there.
- **Busy buttons draw it bare.** They wait by themselves, and a 2nd wait would leave them blank from
  200 to 400 ms.

---

<a id="outside-label"></a>

## A label outside the field

`labelPosition: .outside` follows each platform's guideline, or its native SDK where that's silent
([principle 5](#pairing-principles)).

**Material: above the field.** M3 lines an
[adjacent label](https://m3.material.io/components/text-fields/guidelines#a2c6b301-66b1-412f-991a-bf9b7ad0a012)
up with the container's leading edge. Its
[figure](https://firebasestorage.googleapis.com/v0/b/design-spec/o/projects%2Fgoogle-material-3%2Fimages%2Flx32132w-15.png?alt=media)
measures about 4dp in, its baseline about 12dp above the box, at 12sp in On Surface. So the package
draws it 4dp in, 8dp under a `bodySmall` line box, in an On Surface that only fades with a disabled
field. Compose leaves 4dp under the line box, and gives it the floating label's state colours
([type](https://github.com/androidx/androidx/blob/d246ec4ae9bba4cd43744f7abb5483c61cd34f20/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/TextFieldDefaults.kt#L2356-L2376),
[padding](https://github.com/androidx/androidx/blob/d246ec4ae9bba4cd43744f7abb5483c61cd34f20/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/internal/TextFieldImpl.kt#L439-L448),
[values](https://github.com/androidx/androidx/blob/d246ec4ae9bba4cd43744f7abb5483c61cd34f20/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/internal/TextFieldImpl.kt#L2350-L2365),
[screenshot](https://android.googlesource.com/platform/frameworks/support-golden/+/0a415c3b5d060cc51ece00616ee8d2db020e093c/compose/material3/material3/outlinedTextField_labelPositionAbove_withIcons_andPlaceholder_andSupporting_emulator.png)).
The guideline wins. material_ui has no such position.

**iOS: before the field, in its form row's prefix,** as SwiftUI's
[`LabeledContent`](https://developer.apple.com/documentation/swiftui/labeledcontent) puts it:
centred, in body text, 8pt away. The
[HIG](https://developer.apple.com/design/human-interface-guidelines/text-fields) only says a
separate label helps. cupertino_ui's row leaves no gap after its prefix
([source](https://github.com/flutter/packages/blob/616eb67403d5c3b34847b2b85c79320099c8f6f8/packages/cupertino_ui/lib/src/form_row.dart#L131-L139)),
so off a section the package adds the 8pt. In a section the field's own inset leaves 7, like the
rest of upstream's iOS 14 form spacing
([flutter/flutter#198327](https://github.com/flutter/flutter/issues/198327)).

**Screen readers hear it once, as the field's name,** its
[accessibility label](https://m3.material.io/components/text-fields/accessibility#101b7337-c788-41c8-8027-7884da77bc89)
in M3. Nothing in Flutter ties an outside label to its field, and cupertino_ui's row only does by
chance. So the visible label is hidden from them, and the field carries it as its own semantic
label. Merging the 2 would pull in a trailing button too, like a password toggle. Compose gets this
for free
([source](https://github.com/androidx/androidx/blob/d246ec4ae9bba4cd43744f7abb5483c61cd34f20/compose/foundation/foundation/src/commonMain/kotlin/androidx/compose/foundation/text/input/internal/TextFieldDecoratorModifier.kt#L546-L547)).
SwiftUI reads its label as a stop of its own, and names the field by its placeholder, which goes
once there's text (iOS 18.5 and 26.2).

**Left upstream:** material_ui's filled field without a label is 48dp, not M3's 56
([flutter/flutter#198334](https://github.com/flutter/flutter/issues/198334)),
and TalkBack drops a filled field's label wherever it sits
([flutter/flutter#185266](https://github.com/flutter/flutter/issues/185266)).

[#109](https://github.com/LahaLuhem/platform_adaptive_widgets/issues/109) links the probes.

---

<a id="select-list-in-section"></a>

## A select list in a form section

In a `PlatformFormSection` a select list's rows join the section's: on iOS as SwiftUI's inline
picker does, on Android as Google's own settings group them
([principles 5 and 6](#pairing-principles)).

**iOS: rows in the section's card, the header a row above them.** SwiftUI's
[inline picker](https://developer.apple.com/documentation/swiftui/inlinepickerstyle) does that
inside a section, and VoiceOver reads the header as a heading. Straight in a `Form` the header heads
a section of its own, so off a section the list is cupertino_ui's form section. No header, no row,
as with [`labelsHidden()`](https://developer.apple.com/documentation/swiftui/view/labelshidden()).
Disabled, only the options grey out, but VoiceOver hears the header dimmed too. The
[HIG](https://developer.apple.com/design/human-interface-guidelines/pickers) is silent on it.

cupertino_ui's section draws dividers only between its own children
([source](https://github.com/flutter/packages/blob/616eb67403d5c3b34847b2b85c79320099c8f6f8/packages/cupertino_ui/lib/src/list_section.dart#L461-L466)),
so a list inside one builds the same section without its card. The section clips its card, since a
pressed row paints a plain rectangle
([source](https://github.com/flutter/packages/blob/616eb67403d5c3b34847b2b85c79320099c8f6f8/packages/cupertino_ui/lib/src/list_tile.dart#L319-L334)).
cupertino_ui's list section does that too
([list](https://github.com/flutter/packages/blob/616eb67403d5c3b34847b2b85c79320099c8f6f8/packages/cupertino_ui/lib/src/list_section.dart#L317)),
its form section doesn't
([form](https://github.com/flutter/packages/blob/616eb67403d5c3b34847b2b85c79320099c8f6f8/packages/cupertino_ui/lib/src/form_section.dart#L153)).

**Android: the section header's look, at the section's 16dp.** M3 names a radio group by its title
([accessibility](https://m3.material.io/components/radio-button/accessibility#786b2b90-c001-4eeb-98d7-a320dc31b235))
but shows none inside another group, and Google never nests one. A titled group is a section of its
own
([Settings](https://android.googlesource.com/platform/frameworks/base/+/008444ab4b0b846a884dcbe6de97d8d5cd4e7451/packages/SettingsLib/Spa/spa/src/com/android/settingslib/spa/widget/preference/RadioPreferences.kt#51)),
and a pick-one inside a headed section is a dropdown
([Dark theme](https://android.googlesource.com/platform/packages/apps/Settings/+/b4105a769c098f3a9e80f4f97487cde1118c9ffd/src/com/android/settings/display/darkmode/DarkModeSchedulePreference.kt#111)).
The 2 surveyed apps that do nest one repeat the section header's look, so the package does too
([Firefox](https://github.com/mozilla-firefox/firefox/blob/260512a35473da3c4aff4d6032c1c103667527db/mobile/android/fenix/app/src/main/res/xml/customization_preferences.xml#L50-L75),
[Nextcloud](https://github.com/nextcloud/android/blob/4a105838fa10a4c6445f6113569bda8d748e5c95/app/src/main/res/layout/file_details_sharing_process_fragment.xml#L19-L146)).

**Screen readers:** inside a section the title is a heading a level under the section's, and
names the list's node, so the radio group carries its title as M3 asks.

[#109](https://github.com/LahaLuhem/platform_adaptive_widgets/issues/109) links the probes and the
survey.

---

<a id="section-card"></a>

## An iOS section paints only its card

- **Decision:** the page shows around the card, whatever its colour.
- **Why:** in SwiftUI the `Form` colours the page, and a `Section` only groups rows. cupertino_ui
  has no `Form`, so its sections paint iOS's grey themselves. On any other page that's a band,
  ending where the section does.
- **Why not the theme's page colour:** the scaffold already paints it. A section that did too would
  bring the band back on a page with its own colour or artwork, and hide its white card on a white
  page.
- **The card's shade:** iOS stacks page, card and card-on-card in 3 shades. The card takes the 2nd,
  or the 3rd when the page is closest to the 2nd. An exact match isn't enough: on `#FAFAFA` a white
  card barely shows.
- **Rejected:** a `Form`-like container in the body. The bar takes its colour from the scaffold, so
  it would stay white over a grey form.

---

<a id="one-owner-for-the-open-tab"></a>

## One owner for the open tab

- **Decision:** `PlatformTabScaffold` holds the open tab above both looks, and each look only draws
  it. The body says who switches: a `view` per tab leaves it to the scaffold, a `tabBody` or
  `tabBodyBuilder` to the app.
- **Why:** each look used to decide for itself, and they drifted. iOS opened a tab before the app
  could say no, so a go_router tab that redirected stayed empty. SwiftUI's `TabView` asks first too.
- **`tabBody` next to `tabBodyBuilder`:** go_router's `.indexedStack` shell is 1 widget with a
  `GlobalKey`, so building it for every tab crashes.
- **No setting for a tab that's off:** Material and SwiftUI have one, but the HIG asks not to use it
  ([tab bars](https://developer.apple.com/design/human-interface-guidelines/tab-bars#Best-practices)),
  and cupertino_ui can't draw it.

---

<a id="tap-on-the-open-tab"></a>

## A 2nd tap on the open tab

It scrolls the page up. [M3](https://m3.material.io/components/navigation-bar/guidelines) asks for
that, the HIG is silent, and SwiftUI's `TabView` does it by itself.

On a pushed page the platforms differ:

| iOS                                                            | Android                                                                                                                                                  |
|----------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------|
| Goes back to the tab's 1st page. The next tap scrolls that one | Scrolls the pushed page, like [Google's sample](https://github.com/android/nav3-recipes/tree/main/app/src/main/java/com/example/nav3recipes/multiplestacks) |

- **The scaffold looks for the open page,** since go_router's shell brings navigators it can't know.
- **Rejected:** remembering what got scrolled, which spins a picker wheel and changes its value.
  Listening in `PlatformScaffold`, which misses pages without one.
- **A swipeable `PageView` may scroll the wrong tab.** M3 says not to swipe between tabs.
- **Each tab gets its own scroll controller.** With a shared one, a scroll bar in a 2nd tab never
  showed, and iOS's tap on the status bar moved hidden tabs too.
- **Upstream:** cupertino_ui doesn't [go back](https://github.com/flutter/flutter/issues/62325) or
  [scroll](https://github.com/flutter/flutter/issues/62327) yet.

---

<a id="picker-cancel-and-done"></a>

## Cancel and Done on iOS's date and time popup

| How it closes      | What it picks                                      |
|--------------------|----------------------------------------------------|
| Done               | What the wheel shows                               |
| Cancel             | Nothing                                            |
| A tap outside      | What the wheel was turned to, nothing if it wasn't |
| The app closing it | Nothing                                            |

- **Both buttons:** the HIG wants
  [an obvious way out](https://developer.apple.com/design/human-interface-guidelines/modality#Best-practices),
  and no Done
  [without a Cancel](https://developer.apple.com/design/human-interface-guidelines/sheets#Best-practices).
- **A tap outside** works as in
  [Apple's own picker](https://developer.apple.com/design/human-interface-guidelines/pickers#iOS-iPadOS)
  (SwiftUI, iOS 26.2).
- **Rejected:** letting only Done pick, which drops a turn without a word. Leaving the buttons out,
  since an empty field then never gets the day the wheel opens on.
- **Done is UIKit's word,** as cupertino_ui and material_ui have none. A language iOS lacks gets OK.
- **Plain buttons,** since a `PlatformAppBar` is a lot of code for an app without one.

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
upstream callback itself. That departs from Flutter's `onChanged: null` convention on purpose: "no
callback" never reads as "disabled". For a display-only look, use another widget, like `Text` over a
`PlatformButton` with a no-op.

On Cupertino, a `null` callback isn't always enough. Some cupertino_ui widgets never tell VoiceOver
they're disabled, so `DisabledSemantics` says it until they do. It says "enabled" too: going quiet
hands its node to another widget, and iOS sends VoiceOver to the top of the page.

The disabled look stays each widget's own. Where cupertino_ui draws none (the list tile), a stand-in
would double up once it does. `PlatformActionTile` greys its label, a colour it picks anyway.
[`disabled_state_test.dart`](./test/widget_tests/disabled_state_test.dart) checks both halves on
every disable path, and its canaries go red when upstream closes a gap.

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
  the record leaves it out.

### What this rules out

- A public `PlatformXxxData` record. `PlatformAppBarData` isn't one, it's what a bar of your own
  implements.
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
3. **Null by default**: a record leaves every base field null. A default there wins the merge, and
   the flat field does nothing.
4. **A look's own setting wins**: a record's field never stands behind a `??`, base or not, or
   setting it does nothing.
5. **Finds a base**, so an analyzer change or a file move can't leave 1 and 2 passing on nothing.
6. **Finds fields on every base**, since a new way of declaring them can hide them all, as primary
   constructors did.
7. **A data file is named after a record**, base or not. DCM's own rule only fits a file named after
   its 1st class.

They catch mechanical drift. Which bucket a field belongs in stays a judgement call.

<a id="lost-settings-guard"></a>

### Enforcement: the lost-settings guard

A widget passes each setting on by hand. Upstream's parameters are optional, so a forgotten one
compiles and does nothing, as a tab's `key` did on Android in 3.0.0.
[`test/guards/lost_settings.dart`](./test/guards/lost_settings.dart) fails the PR when:

1. **Nothing reads a setting.**
2. **One look doesn't read it.**
3. **An upstream parameter doesn't get the setting of its name.**

So a widget that only passes settings on needs 1 scenario, that it works: this guard only reads the
code, and a flipped `enabled` gets past it. Values the package works out need their own, and so does
a setting upstream takes but ignores.

---

<a id="cross-platform-field-mappings"></a>

## Cross-platform field mappings

Fields whose name, type or meaning differs from the upstream parameter they feed, like
`activeThumbColor` ↔ `thumbColor`, or a `Color?` fed to Cupertino's non-null `Color`.

| Widget                  | Package field                | Material maps to                                                       | Cupertino maps to                                                                                  | Notes                                                                                                                                                                      |
|-------------------------|------------------------------|------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `PlatformApp`           | `shortcuts`, `actions`       | `MaterialApp.shortcuts`, `.actions`                                    | `CupertinoApp.shortcuts`, `.actions`                                                               | Go on top of Flutter's own, where upstream replaces them and an app with 1 shortcut loses Tab.                                                                             |
| `PlatformSwitch`        | `activeThumbColor`           | `Switch.activeThumbColor`                                              | `CupertinoSwitch.thumbColor`                                                                       | Cupertino's is the active colour too, so the package's name says so.                                                                                                       |
| `PlatformSwitch`        | `mouseCursor`                | `Switch.mouseCursor` (`MouseCursor?`)                                  | `CupertinoSwitch.mouseCursor` (`WidgetStateProperty<MouseCursor>?`)                                | Takes the `WidgetStateProperty`. Material gets it as a `WidgetStateMouseCursor`.                                                                                           |
| `PlatformSlider`        | `thumbColor`                 | `Slider.thumbColor` (`Color?`)                                         | `CupertinoSlider.thumbColor` (`Color`, non-null, default `CupertinoColors.white`)                  | `Color?`. Material passes it through, keeping the theme's. Cupertino falls back to `kDefaultCupertinoSliderThumbColor`.                                                    |
| `PlatformProgressBar`   | `height`                     | `LinearProgressIndicator.minHeight` (`double?`)                        | `CupertinoLinearActivityIndicator.height` (`double`, non-null, default `4.5`)                      | `double?`. Material passes it through. Cupertino falls back to `kDefaultCupertinoProgressBarHeight`.                                                                       |
| `PlatformListTile`      | `title`                      | `ListTile.title` (`Widget?`)                                           | `CupertinoListTile.title` (`Widget`, required non-null)                                            | Required, as Cupertino needs one.                                                                                                                                          |
| `PlatformListTile`      | `leadingWidth`               | `ListTile.minLeadingWidth` (`double?`)                                 | `CupertinoListTile.leadingSize` (`double`, non-null, default `28.0` for base / `30.0` for notched) | `double?`. Material passes it through. Cupertino falls back to `kDefaultCupertinoListTileLeadingSize`, or `kDefaultCupertinoNotchedListTileLeadingSize` when notched.      |
| `PlatformListTile`      | `color`                      | `ListTile.tileColor` (`Color?`)                                        | `CupertinoListTile.backgroundColor` (`Color?`)                                                     | Name only.                                                                                                                                                                 |
| `PlatformListTile`      | `padding`                    | `ListTile.contentPadding` (`EdgeInsetsGeometry?`)                      | `CupertinoListTile.padding` (`EdgeInsetsGeometry?`)                                                | Name only.                                                                                                                                                                 |
| `PlatformExpansionTile` | `child`                      | `ExpansionTile.children` (`List<Widget>`, default `<Widget>[]`)        | `CupertinoExpansionTile.child` (`Widget`, required non-null)                                       | One required `child`, as Cupertino needs. Material wraps it as `[child]`.                                                                                                  |
| `PlatformSearchBar`     | `hintText`                   | `SearchBar.hintText` (`String?`)                                       | `CupertinoSearchTextField.placeholder` (`String?`)                                                 | Name only, the same as `PlatformTextField.hintText`.                                                                                                                       |
| `PlatformSearchBar`     | `leading`                    | `SearchBar.leading` (`Widget?`)                                        | `CupertinoSearchTextField.prefixIcon` (`Widget`, non-null, default `Icon(CupertinoIcons.search)`)  | `Widget?`. Material passes it through. Cupertino falls back to `kDefaultCupertinoSearchBarLeading`.                                                                        |
| `PlatformSearchBar`     | `autoFocus`                  | `SearchBar.autoFocus` (`bool`, default `false`)                        | `CupertinoSearchTextField.autofocus` (`bool`, default `false`)                                     | Name only, in Material's casing.                                                                                                                                           |
| `PlatformSearchBar`     | `isEnabled`                  | `SearchBar.enabled` (`bool`, default `true`)                           | `CupertinoSearchTextField.enabled` (`bool?`, `null` means enabled)                                 | One non-null `bool` ([why](#callback-nullability)).                                                                                                                        |
| `PlatformTabScaffold`   | `restorationId`              | `Scaffold.restorationId`                                               | None                                                                                               | The scaffold saves its open tab too, as upstream's only does without a controller.                                                                                         |
| `PlatformTextField`     | `hintText`                   | `TextField.decoration.hintText` (`String?` inside `InputDecoration`)   | `CupertinoTextField.placeholder` (`String?`, top-level)                                            | A placeholder in Cupertino's record wins.                                                                                                                                  |
| `PlatformTextField`     | `prefix`                     | `TextField.decoration.prefixIcon` (`Widget?` inside `InputDecoration`) | `CupertinoTextField.prefix` (`Widget?`, top-level, visibility via `prefixMode`)                    | Material's `prefixIcon`, which always shows, not `prefix`, which waits for focus. A prefix in Cupertino's record wins.                                                     |
| `PlatformTextField`     | `suffix`                     | `TextField.decoration.suffixIcon` (`Widget?` inside `InputDecoration`) | `CupertinoTextField.suffix` (`Widget?`, top-level, visibility via `suffixMode`)                    | Symmetric to `prefix`: maps to Material's `suffixIcon`.                                                                                                                    |
| `PlatformTextField`     | `isEnabled`                  | `TextField.enabled` (`bool?`, `null` means enabled)                    | `CupertinoTextField.enabled` (`bool`, default `true`)                                              | One non-null `bool` ([why](#callback-nullability)).                                                                                                                        |
| `PlatformTextField`     | `cursorRadius`               | `TextField.cursorRadius` (`Radius?`)                                   | `CupertinoTextField.cursorRadius` (`Radius`, non-null, default `Radius.circular(2)`)               | `Radius?`. Material passes it through, which leaves it square. Cupertino reads `const CupertinoTextField().cursorRadius`.                                                  |
| `PlatformTextField`     | `cursorOpacityAnimates`      | `TextField.cursorOpacityAnimates` (`bool?`)                            | `CupertinoTextField.cursorOpacityAnimates` (`bool`, non-null, default `true`)                      | `bool?`. Material passes it through, which blinks. Cupertino reads `const CupertinoTextField().cursorOpacityAnimates`.                                                     |
| `PlatformTextField`     | `label`                      | `TextField.decoration.labelText` (`String?` in `InputDecoration`)      | `CupertinoTextField.placeholder` (`String?`)                                                       | Optional until the next major. Cupertino shows it as the placeholder unless there's a `hintText`, and names the field with it.                                             |
| `PlatformTextField`     | `labelPosition`              | `decoration.labelText` inside, a label above the field outside         | the placeholder inside, `CupertinoFormRow.prefix` outside                                          | Outside takes a `label`. An expanding field sits in no row on Cupertino, so it can't put one there. [Why](#outside-label).                                                 |
| `PlatformTextField`     | `validity`                   | `TextField.decoration.errorText` (`String?`)                           | `CupertinoFormRow.error` (`Widget?`)                                                               | An invalid one's message, while enabled. Once one's passed, Material keeps a line for it. Cupertino keeps the field in its row either way, so an error doesn't rebuild it. |
| `PlatformTextFormField` | `label`                      | `TextFormField.decoration.labelText` (`String?` in `InputDecoration`)  | `CupertinoTextFormFieldRow.placeholder` (`String?`)                                                | Required. Cupertino shows it as the placeholder unless there's a `hintText`, and always names the row with it, since the placeholder stops naming a filled field.          |
| `PlatformTextFormField` | `labelPosition`              | `decoration.labelText` inside, a label above the field outside         | the placeholder inside, `CupertinoTextFormFieldRow.prefix` outside                                 | [Why](#outside-label).                                                                                                                                                     |
| `PlatformTextFormField` | `hintText`                   | `TextFormField.decoration.hintText` (`String?` in `InputDecoration`)   | `CupertinoTextFormFieldRow.placeholder` (`String?`)                                                | On Cupertino it takes the label's place as the placeholder.                                                                                                                |
| `PlatformTextFormField` | `isEnabled`                  | `TextFormField.enabled` (`bool?`, `null` means enabled)                | `CupertinoTextFormFieldRow.enabled` (`bool?`, `null` means enabled)                                | One non-null `bool`. While it's false, neither look gets the validator, since Flutter's `Form` validates a disabled field anyway.                                          |
| `PlatformTextFormField` | `enableInteractiveSelection` | `TextFormField.enableInteractiveSelection` (`bool?`)                   | `CupertinoTextFormFieldRow.enableInteractiveSelection` (`bool`, default `true`)                    | `bool?`. Material passes it through. Cupertino falls back to `true`.                                                                                                       |

### When to add an entry

Every field whose name, type or meaning differs from upstream's gets a row, and its dartdoc says
what it maps to, naming the conversion where the type differs.

### Choosing the unified surface

When the 2 underlying parameters diverge:

- **Names differ:** take the clearer one. `activeThumbColor` beats `thumbColor`, which leaves
  "active or inactive?" open.
- **Types differ:** take the looser one, so neither side loses anything. Material `Color?` and
  Cupertino `Color` make `Color?`, Cupertino filling in its own default
  ([left-out fields](#left-out-fields)). `MouseCursor?` and `WidgetStateProperty<MouseCursor>?` make
  the latter, a `WidgetStateMouseCursor` on Material.
- A third name only when both are bad.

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
`null` still turns the menu off. It switches on `designLanguage`, so the other look's builder
[drops out](#aot-pruning-rules). Where `null` has no meaning of its own, the field stays nullable
and the call fills it in, `heroTag ?? const CupertinoNavigationBar().heroTag`.

A record defaults to its `const` empty one, never `null`, so a left-out record and a left-out field
send the same thing.

A field that does better than upstream, say by reading a theme upstream skips, is a change of its
own, with its reason on the guard's list.

**Enforcement:** the [upstream-default guard](./test/guards/upstream_defaults.dart) traces each
value sent to an optional material_ui or cupertino_ui parameter back to the field's default, and
fails where it isn't upstream's, unless it's on the list of the package's own picks with its reason.
CI resolves the newest upstream, so a copy goes red as soon as upstream moves. Values built in code,
like a closure or a widget that isn't `const`, aren't checked. It also fails a record parameter that
can be null.

---

<a id="src-layout"></a>

## A folder per widget, `internal/` for the rest

- **Chosen:** each category (`dialogs/`, `interaction/`, `layout/`, `painting/`) holds a folder per
  widget, named without `platform_`, with the widget, its records and the types only its API takes.
  A public type several widgets take sits at the category's root, like
  `dialogs/platform_action_kind.dart`. Every file the barrel doesn't export sits in its category's
  `internal/`, one per category even for a helper one widget uses. The base classes sit in
  `foundation/`. Tests and snippets mirror these paths, ending in `_test.dart` and `_snippet.dart`.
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
  `debugDefaultTargetPlatformOverride` for previews, like the example's. `PlatformApp` starts afresh
  then, so no widget handles its look changing.
- **No `platforms:` block** in `pubspec.yaml`, so pub.dev reads support off the code, which is every
  platform. A block would only take some away.
- **Phones are the target, for now.** Desktop only has to work, in one of the 2 looks.
- **A third look** (`macos_ui`, `fluent_ui`) is a new enum value, and the compiler lists every
  switch that needs an arm.

---

<a id="aot-pruning-rules"></a>

## AOT pruning: which patterns prune, which leak

Release builds should carry only the look they show. `designLanguage` has the same
`@pragma('vm:platform-const-if', !kDebugMode)` as `defaultTargetPlatform`, so AOT folds it to a
constant before working out what the app can reach. It's a getter, since a field would keep its
first read and debug builds would stop following `debugDefaultTargetPlatformOverride`.

Whether the other arm drops out depends on the shape you write.
[`doc/design_language.md`](./doc/design_language.md) says which to use, and
[`doc/costs.md`](./doc/costs.md#patterns) what each one keeps. Why the rest leak:

- **A `_` arm, `||`, `when`, `==` or `if-case` on `designLanguage`:** AOT can't fold it early,
  so what the other arm builds stays.
- **A getter on the value,** like `designLanguage.isMaterial`: it can't take the pragma, so the
  package ships none.
- **A value selector** (`platformValue` and co): both values are built at the call site, before it
  picks one.
- **A closure or tear-off passed as an argument** (`PlatformWidget`, the lazy selectors): the
  tree-shaker counts every one as run, even one nothing calls
  ([source](https://github.com/dart-lang/sdk/blob/fa8c1270c374c1346931583a17c3b7f278d3822d/pkg/vm/lib/transformations/type_flow/summary_collector.dart#L1897)).

### Internal rules the package follows

1. **`showPlatformXxx` functions switch on `designLanguage` first**, and each arm calls only its own
   look's code.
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
- **Shared:** every demo. Only how the app starts and moves between tabs differs, and
  [`AppArgs.isUsingGoRouter`](./example/lib/features/core/data/models/app_args.dart) says which one
  runs.
- **Checking a change:** anything touching `PlatformApp`, `PlatformTabScaffold` or navigation runs
  both, on Android and iOS.
