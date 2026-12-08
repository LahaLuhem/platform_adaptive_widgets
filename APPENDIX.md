# APPENDIX, `platform_adaptive_widgets`

Consolidated source of truth for design decisions, rejected paths, and non-obvious technical
trade-offs.

READMEs and `.ai/AGENTS.md` reference sections here by anchor (e.g.
`APPENDIX.md#platform-widget-base-hierarchy`). **Headings below are load-bearing**, each carries an
explicit `<a id="…">` anchor immediately above it. When renaming a heading, keep the anchor stable
or grep-and-update every caller.

---

<a id="ai-files-symlinked"></a>

## `AGENTS.md` and `CLAUDE.md` are symlinks into `.ai/`

- **Decision:** the canonical text for both files lives under `.ai/`. The repo root holds symlinks
  (`AGENTS.md → .ai/AGENTS.md`, `CLAUDE.md → .ai/CLAUDE.md`). The example subdirectory follows the
  same pattern (`example/AGENTS.md → example/.ai/AGENTS.md`).
- **Why:** Claude Code (and most other coding agents) auto-discover `CLAUDE.md` / `AGENTS.md` at the
  project root, but 2 more loose Markdown files at the root add visual noise to the file tree.
  Scoping the agent-guidance files under `.ai/` keeps them together. The root symlinks preserve
  auto-discovery.
- **Cross-platform note:** symlinks survive `git clone` on macOS/Linux. On Windows hosts without
  symlink support enabled, the file may show up as a small text file containing the link target. If
  that ever bites a contributor, the fallback is to drop the symlinks and keep real files at root,
  hand-syncing the content (or to delete the duplicates under `.ai/`).

---

<a id="public-api-via-single-export-file"></a>

## Public API funnelled through `lib/platform_adaptive_widgets.dart`

- **Chosen:** `lib/platform_adaptive_widgets.dart` is the only file callers import. Implementation
  lives in `lib/src/`. Nothing in `src/` is intended to be imported directly. The entry file
  consists entirely of `export 'src/…';` lines.
- **Why:** Dart doesn't have a hard public/private boundary between library files, anything under
  `lib/` is importable. The single-entry + `lib/src/` convention is how the ecosystem signals
  private intent. It also gives one place to audit the public surface when planning a release, and
  one place to control re-exports.
- **Locked with `@internal`.** Anything public in `src/` that the entry file doesn't export, like
  a route helper or a row 2 widgets share, carries `@internal`. Another package that imports it
  anyway gets a warning, and so does an `export` of it here.
  [`test/guards/internal_lock.dart`](./test/guards/internal_lock.dart) fails on one that
  misses it.
- **Implication for refactors:** moving code *within* `lib/src/` is free (private), as long as the
  matching `export 'src/…';` line in `lib/platform_adaptive_widgets.dart` is updated to the new
  path. Moving anything *into or out of* the re-export list is a semver-visible change, minor for
  additions, major for removals or signature changes.
- **`show` for a file that mixes in `@internal` code,** like the base's, never `hide`: `show` names
  the public surface outright, while `hide` lets out anything added to the file later. Adding a
  `show` to an export that had none is a public-API change, since whatever it leaves out is a
  removal.

---

<a id="platform-widget-base-hierarchy"></a>

## `PlatformWidgetBase` is an abstract base, not a function or mixin

- **Chosen:** every `PlatformXxx` extends one of the 4 bases in
  [`platform_widget_base.dart`](./lib/src/models/platform_widget_base.dart). Their `build` is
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

- **Chosen:** each `PlatformXxx` builds the actual Material widget on Android and the actual
  Cupertino widget on iOS. Nothing goes through `Switch.adaptive`, `AlertDialog.adaptive` and
  friends.
- **Why:** an `.adaptive` constructor bolts iOS onto a Material widget. It keeps the whole Material
  parameter list, so plenty of params quietly do nothing on iOS and nothing tells you which.
  Building the real widget per platform keeps every param meaningful where it's offered, see
  [field classification](#field-classification).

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
   package that already does the job isn't a patch.

---

<a id="destructive-look"></a>

## A delete or discard is red on both looks

Cupertino follows the HIG, which keeps an alert's Delete plain since the person asked for it. M3 has
no destructive style and keeps its error roles for error states, so Material follows common practice
([principle 4](#pairing-principles)): every delete and discard takes the error roles, through
`MaterialDestructiveTheme`. A per-theme cache measured within noise of a fresh theme per build. A
red brand's `primary` lands on `error`'s hue, as it does for M3's own error states.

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

---

<a id="field-classification"></a>

## Field classification: functional vs visual

Every parameter on a `PlatformXxx` widget (or `showPlatformXxx` helper) falls into exactly one of 3
buckets. The bucket determines where the field lives and whether per-platform override is possible.

### Buckets

- **Functional**: identity, control, callbacks, state-gating, input data, behavioral tuning. Things
  that should never differ by platform, the library's value proposition is "same behavior, different
  look".
  - Identity / control: `widgetKey`, `key`, `focusNode`, `controller`, `undoController`,
    `scrollController`, `restorationId`, `groupId`.
  - Callbacks: `onPressed`, `onChanged`, `onTap`, `onFocusChange`, `onSubmitted`,
    `onEditingComplete`, `onLongPress`.
  - State-gating: `isEnabled`, `enabled`, `readOnly`, `autofocus`.
  - Input data: `value`, `child`, `placeholder`, `text`.
  - Behavioral tuning: `autocorrect`, `enableSuggestions`, `dragStartBehavior`, `maxLines`,
    `maxLength`, `keyboardType`, `textInputAction`, `textCapitalization`.
- **Visual, shared across platforms**: visual concept that exists on both platforms' underlying
  widgets (possibly under different parameter names or types. See
  [`#cross-platform-field-mappings`](#cross-platform-field-mappings)). E.g. `activeThumbColor`,
  `activeTrackColor`, `padding`, `cursorColor`. Per-platform override is possible, callers may want
  different shades on iOS vs Android.
- **Platform-only**: concept (visual or functional) exists on one platform's underlying widget with
  no equivalent on the other. Visual examples: Material's `ButtonStyle`, `MaterialTapTargetSize`,
  `splashRadius`. Cupertino's `applyTheme`, `onLabelColor`, `crossAxisAlignment`,
  `CupertinoButtonSize`. Functional example: `CupertinoProgressIndicatorData.animating` (toggle for
  Cupertino's spinner, no Material equivalent). When a concept has no equivalent on the other
  platform, there's nothing to keep in sync, it belongs on the per-platform record regardless of
  whether it would otherwise be visual or functional.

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

- **Functional flat on the widget.** Callers write `PlatformSwitch(value: …, onChanged: …)`: reads
  like a normal Flutter widget. There is no public `PlatformXxxData` class to construct at call
  sites. The type system forbids passing actions through per-platform records.
- **Shared visual flat + overridable.** Default reads ergonomically
  (`activeThumbColor: Colors.green` once), and callers wanting different shades per platform reach
  for `materialXxxData` / `cupertinoXxxData`.
- **Private `_PlatformXxxData` base, not public.** Exists only so per-platform records inherit
  shared-visual fields via `super.x` forwarding, compile-time-checked, no codegen needed for that
  edge. (The other 2 edges, the widget mirroring the base's fields, and the `??` build-method
  wiring, are *not* compiler-checked. They're held by the parity guard, see
  [*Enforcement*](#field-classification) below.) Never exported from
  [`lib/platform_adaptive_widgets.dart`](./lib/platform_adaptive_widgets.dart), so callers never see
  it.

### Rule of thumb for new fields

1. Does the concept exist on both platforms' underlying widgets (possibly under different parameter
   names or types. See [`#cross-platform-field-mappings`](#cross-platform-field-mappings))?
   - **No** → platform-only, lives on `MaterialXxxData` or `CupertinoXxxData` (whichever platform
     exposes the concept). Visual or functional doesn't matter, there's no cross-platform sync to
     enforce. Skip to #3.
   - **Yes** → continue to #2.
2. Could this field's value reasonably differ by platform on the same caller's app screen?
   - **No** → functional, flat `const` param on the widget.
   - **Yes** → shared visual, on `_PlatformXxxData` base + flat widget param.
3. **Don't invent a unifying abstraction** for fields that are only superficially similar. If
   `MaterialFoo.color` paints fill and `CupertinoFoo.tint` paints border, they're 2 platform-only
   fields, not a shared visual.

<a id="callback-nullability"></a>

### Callback nullability

For function-typed fields (callbacks, listeners), the functional-bucket rule forks based on whether
the callback is essential to the widget:

- **Essential callbacks**: the widget is meaningless without them (`PlatformSwitch.onChanged`,
  `PlatformButton.onPressed`). Declared as `required ValueChanged<T>` / `required VoidCallback`:
  non-null. The caller must provide one.
- **Optional observation callbacks**: the widget works without them. The caller opts in to be
  notified (`onFocusChange`, `onHover`, image error listeners). Declared as `ValueChanged<T>?` /
  `VoidCallback?`: nullable, no `required`.

**Never** use callback nullability to encode "disabled" state. `isEnabled: bool` is the only
disabling mechanism, the underlying platform widget receives a `null` callback when
`isEnabled: false`, but the package's public API keeps the 2 concerns separate.

On Cupertino, a `null` callback isn't always enough. Some cupertino_ui widgets never tell VoiceOver
they're disabled, so `DisabledSemantics` adds that half, which stays right once upstream catches up.
The disabled look stays each widget's own: where cupertino_ui draws none (the list tile), a
stand-in would double up once upstream draws one.
[`disabled_state_test.dart`](./test/widget_tests/disabled_state_test.dart) checks both halves on
every disable path, and its canaries go red when upstream closes a gap.

This is a deliberate deviation from Flutter's `Widget.onChanged: null = disabled` convention. The
trade-off, more explicit at call sites, no nullability dance, no ambiguity between "no callback
registered" and "widget disabled", is worth the divergence for a package whose value proposition is
explicit, behavior-stable adaptation.

When a widget is fundamentally interactive but a caller wants a display-only variant, the right
answer is to use a different widget (e.g. `Text` instead of `PlatformButton` with a no-op callback),
not to make the callback nullable.

### Carve-outs

- **Callbacks tightly coupled to a single visual field** (e.g. `onActiveThumbImageError` for
  `activeThumbImage`) follow that visual field's bucket, not the general "callbacks are functional"
  rule. They're a parameter of the visual field, not an independent action.
- **Emphasis and action kind** (`PlatformButton.emphasis`, `.actionKind`) change the look, yet live
  flat on the widget with no per-platform override, like functional fields. Both platforms read the
  one value, so a button can't rank differently on each, or turn destructive on one only.
- **Bar content is shared as data, raw widgets per platform.** `PlatformAppBar.actions` and
  `.primaryAction` take `PlatformBarAction`s, which the bar builds into each platform's own bar
  button, so none can misfit the bar. A raw widget goes only in a per-platform slot
  (`MaterialAppBarData.leading` and `.actions`, `CupertinoNavigationBarData.leading` and
  `.trailing`), which replaces that side's own. The leading has no shared slot, since both bars fill
  it themselves: back, a full-screen dialog's or a sheet's close or Cancel, Material's drawer
  button. The rule is about what the bar draws, not how that moves.
- **`showPlatformXxx` helpers** apply the same rule: functional params flat on the function
  signature. Visual via per-platform records.
- **Platform-only *capabilities*, not just fields.** A whole feature can exist on one platform and
  be disallowed on the other, then it's a platform-only field with no shared/common form.
  `MaterialTabScaffoldData.appBar` is the worked example: Material permits a persistent top app bar
  above tab content (a `Scaffold` with *both* `appBar` and `bottomNavigationBar`), but iOS's HIG
  structures each tab as its own navigation stack with its own nav bar and `CupertinoTabScaffold`
  has no top-bar slot, so the unified tab app bar is Material-only by design, never a shared param.
  (Contrast `bottomNavigationBar`, which `PlatformTabScaffold` *owns*, it builds the tab bar, so
  that slot is exposed on neither record.)

### What this rules out

- A public `PlatformXxxData` class, the shared-visual base is private.
- **Cross-platform** functional fields (callbacks, controllers, value, state-gating that exist on
  both platforms) on `MaterialXxxData` or `CupertinoXxxData`. If the concept exists on both, it must
  be flat on the widget, never in a per-platform record. (Platform-only functional fields, e.g.
  `MaterialProgressIndicatorData.value`, are the exception: they have no other home since the
  concept doesn't exist on the other side.)
- Direct passthrough to `Switch` / `CupertinoSwitch` constructor signatures. The widget still owns
  its public API. Per-platform records do not leak the underlying widget's full surface.

<a id="parity-guard"></a>

### Enforcement: the data ↔ widget parity guard

The 2 halves of this contract the Dart compiler does **not** check are guarded by a static AST test
that runs on every PR (in CI's Tests job, `ci / Tests`, from
[dartender's `ci.yml`](https://github.com/LahaLuhem/dartender/blob/main/.github/workflows/ci.yml)):
[`test/guards/data_widget_parity.dart`](./test/guards/data_widget_parity.dart). For every canonical
widget, those whose shared-visual fields live on a private `_PlatformXxxData` base, it checks:

1. **Field-set parity**: every field on the `_PlatformXxxData` base also exists as a flat field on
   the matching `PlatformXxx` widget. Dart already checks `super.x` forwarding (base → records) and
   constructor-params → field declarations, but nothing forces the widget to mirror the base: a base
   field with no flat twin compiles, yet can never be set at the call site.
2. **Build-method wiring**: every base field is merged via `materialXxxData.field ?? field` in
   `buildMaterial` *and* `cupertinoXxxData.field ?? field` in `buildCupertino` (the resolution
   idiom from [*Where each bucket lives*](#field-classification)). A forgotten or misdirected
   fallback compiles, type-checks, and silently drops the per-platform override, the more dangerous
   edge, and the one the compiler is blindest to.
3. **Every record field is read**: every field of every `MaterialXxxData` and `CupertinoXxxData`,
   canonical widget or not, is read somewhere in `lib/src/`. A field nothing reads compiles, yet
   drops what the caller set. Deprecated fields are skipped, since they may do nothing.
4. **Finds a base**, so a future analyzer-AST change or a `lib/src/models/` move can't quietly
   reduce 1 and 2 to a vacuous pass.
5. **Finds fields on every base**, since a new way of declaring them hides them all: the move to
   primary constructors did, and 1 and 2 passed on nothing until this one.

1 to 3 catch the *mechanical* drift modes (a new shared field left unmirrored, wired in only one
builder, or read nowhere). They don't adjudicate whether a field *belongs* on the shared base vs a
per-platform record. That's the human judgement the buckets above describe.

---

<a id="cross-platform-field-mappings"></a>

## Cross-platform field mappings

Shared-visual fields where the package's unified surface diverges from the underlying widget
parameter on one or both platforms, either by **name** (e.g. `activeThumbColor` ↔ `thumbColor`) or
by **type / nullability** (e.g. the package's `Color?` passed to a `Color` non-null Cupertino
parameter). Each row maps a single package field to its native counterparts.

| Widget                  | Package field           | Material maps to                                                       | Cupertino maps to                                                                                  | Notes                                                                                                                                                                                                                                                                                                                                                                                                                                    |
|-------------------------|-------------------------|------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `PlatformSwitch`        | `activeThumbColor`      | `Switch.activeThumbColor`                                              | `CupertinoSwitch.thumbColor`                                                                       | Cupertino's `thumbColor` represents the active-state thumb color (no inactive equivalent on Cupertino's single-thumb design). The package's `active` prefix disambiguates.                                                                                                                                                                                                                                                               |
| `PlatformSwitch`        | `mouseCursor`           | `Switch.mouseCursor` (`MouseCursor?`)                                  | `CupertinoSwitch.mouseCursor` (`WidgetStateProperty<MouseCursor>?`)                                | Package unifies as `WidgetStateProperty<MouseCursor>?`. Material branch resolves to a single `MouseCursor` via `.resolve({.selected, .hovered, .focused, .disabled})` at build time.                                                                                                                                                                                                                                                     |
| `PlatformSlider`        | `thumbColor`            | `Slider.thumbColor` (`Color?`)                                         | `CupertinoSlider.thumbColor` (`Color`, non-null, default `CupertinoColors.white`)                  | Package exposes `Color?`. Material branch passes through (theme fallback intact when null). Cupertino branch falls back to `kDefaultCupertinoSliderThumbColor = CupertinoColors.white` when null.                                                                                                                                                                                                                                        |
| `PlatformProgressBar`   | `height`                | `LinearProgressIndicator.minHeight` (`double?`)                        | `CupertinoLinearActivityIndicator.height` (`double`, non-null, default `4.5`)                      | Package exposes `double?`. Material passes through (theme fallback intact when null). Cupertino branch substitutes `kDefaultCupertinoProgressBarHeight` when null.                                                                                                                                                                                                                                                                       |
| `PlatformListTile`      | `title`                 | `ListTile.title` (`Widget?`)                                           | `CupertinoListTile.title` (`Widget`, required non-null)                                            | Package requires `Widget title` non-null to satisfy Cupertino's stricter contract. The previous package crashed at runtime when both `title` and `materialListTileData?.title` were null on iOS.                                                                                                                                                                                                                                         |
| `PlatformListTile`      | `leadingWidth`          | `ListTile.minLeadingWidth` (`double?`)                                 | `CupertinoListTile.leadingSize` (`double`, non-null, default `28.0` for base / `30.0` for notched) | Package exposes `double?`. Material passes through. Cupertino branch substitutes `kDefaultCupertinoListTileLeadingSize` for the base variant or `kDefaultCupertinoNotchedListTileLeadingSize` for the notched variant when null.                                                                                                                                                                                                         |
| `PlatformListTile`      | `color`                 | `ListTile.tileColor` (`Color?`)                                        | `CupertinoListTile.backgroundColor` (`Color?`)                                                     | Same `Color?` nullability on both, differ only by parameter name. Package's `color` chosen for brevity.                                                                                                                                                                                                                                                                                                                                  |
| `PlatformListTile`      | `padding`               | `ListTile.contentPadding` (`EdgeInsetsGeometry?`)                      | `CupertinoListTile.padding` (`EdgeInsetsGeometry?`)                                                | Same `EdgeInsetsGeometry?` nullability on both, differ only by parameter name.                                                                                                                                                                                                                                                                                                                                                           |
| `PlatformExpansionTile` | `child`                 | `ExpansionTile.children` (`List<Widget>`, default `<Widget>[]`)        | `CupertinoExpansionTile.child` (`Widget`, required non-null)                                       | Package exposes a single `Widget child` (required non-null) since Cupertino requires it. Material branch wraps as `[child]`. Callers wanting multiple Material children wrap with `Column` at the call site.                                                                                                                                                                                                                             |
| `PlatformSearchBar`     | `hintText`              | `SearchBar.hintText` (`String?`)                                       | `CupertinoSearchTextField.placeholder` (`String?`)                                                 | Same `String?` nullability on both, differ only by parameter name. Package's `hintText` chosen to mirror Material's term and the package's own `PlatformTextField.hintText`.                                                                                                                                                                                                                                                             |
| `PlatformSearchBar`     | `leading`               | `SearchBar.leading` (`Widget?`)                                        | `CupertinoSearchTextField.prefixIcon` (`Widget`, non-null, default `Icon(CupertinoIcons.search)`)  | Package exposes `Widget?`. Material passes through. Cupertino branch substitutes `kDefaultCupertinoSearchBarLeading` when null.                                                                                                                                                                                                                                                                                                          |
| `PlatformSearchBar`     | `autoFocus`             | `SearchBar.autoFocus` (`bool`, default `false`)                        | `CupertinoSearchTextField.autofocus` (`bool`, default `false`). Note lower-`f`                     | Same `bool` default `false` on both, differ only by `F`/`f` case. Package picks Material's `autoFocus` (camelCase) as the canonical spelling.                                                                                                                                                                                                                                                                                            |
| `PlatformSearchBar`     | `isEnabled`             | `SearchBar.enabled` (`bool`, default `true`)                           | `CupertinoSearchTextField.enabled` (`bool?`, `null` means enabled)                                 | Package collapses both to a single non-null `bool` named `isEnabled` per the package convention (see `#callback-nullability`). Cupertino's tri-state is reduced to the same boolean.                                                                                                                                                                                                                                                     |
| `PlatformTextField`     | `hintText`              | `TextField.decoration.hintText` (`String?` inside `InputDecoration`)   | `CupertinoTextField.placeholder` (`String?`, top-level)                                            | Material has no top-level placeholder, it lives inside the [InputDecoration] blob. The package surfaces a flat `hintText: String?` on the widget, merged into Material's decoration via `decoration.copyWith(hintText: …)` at build time (data-class `decoration.hintText` wins when set, flat fills the gap), and passed directly to Cupertino's top-level `placeholder` (with `cupertinoTextFieldData.placeholder` override when set). |
| `PlatformTextField`     | `prefix`                | `TextField.decoration.prefixIcon` (`Widget?` inside `InputDecoration`) | `CupertinoTextField.prefix` (`Widget?`, top-level, visibility via `prefixMode`)                    | Maps to Material's `prefixIcon` (always-visible icon slot), *not* `decoration.prefix` (focus-dependent visibility). The flat slot is merged into Material's decoration the same way as `hintText`. Same data-class-wins precedence on each side.                                                                                                                                                                                         |
| `PlatformTextField`     | `suffix`                | `TextField.decoration.suffixIcon` (`Widget?` inside `InputDecoration`) | `CupertinoTextField.suffix` (`Widget?`, top-level, visibility via `suffixMode`)                    | Symmetric to `prefix`: maps to Material's `suffixIcon`.                                                                                                                                                                                                                                                                                                                                                                                  |
| `PlatformTextField`     | `isEnabled`             | `TextField.enabled` (`bool?`, `null` means enabled)                    | `CupertinoTextField.enabled` (`bool`, default `true`)                                              | Package collapses both to a single non-null `bool` named `isEnabled` per the package convention. Material's nullable accepts the non-null `bool` straight through.                                                                                                                                                                                                                                                                       |
| `PlatformTextField`     | `cursorRadius`          | `TextField.cursorRadius` (`Radius?`)                                   | `CupertinoTextField.cursorRadius` (`Radius`, non-null, default `Radius.circular(2)`)               | Package exposes `Radius?`, `null` by default. Material passes it through, which leaves the cursor square. Cupertino reads `const CupertinoTextField().cursorRadius` when null.                                                                                                                                                                                                                                                           |
| `PlatformTextField`     | `cursorOpacityAnimates` | `TextField.cursorOpacityAnimates` (`bool?`)                            | `CupertinoTextField.cursorOpacityAnimates` (`bool`, non-null, default `true`)                      | Package exposes `bool?`, `null` by default. Material passes it through, which blinks. Cupertino reads `const CupertinoTextField().cursorOpacityAnimates` when null.                                                                                                                                                                                                                                                                      |

### When to add an entry

During a widget's review phase, every shared-visual field where the underlying parameter diverges
from the package's chosen unified surface, either by name or by type / nullability, gets a row here.
**Same fact, 3 places to repeat it**: this table, the dartdoc on the widget's flat field, and the
dartdoc on `_PlatformXxxData`'s field. All 3 say "maps to `UnderlyingWidget.nativeParam` on iOS /
Android", and where the type diverges, name the conversion the build method performs.

### Choosing the unified surface

When the 2 underlying parameters diverge:

- **Names differ.** Prefer the less ambiguous name, `activeThumbColor` beats `thumbColor` because
  the latter silently raises "active or inactive?".
- **Names match, types / nullability differ.** Prefer the looser type so neither platform's full
  surface is lost: Material `Color?` + Cupertino `Color` → package exposes `Color?` and the
  Cupertino branch supplies Cupertino's own default when null (see
  [what a left-out field sends](#left-out-fields)). Material `MouseCursor?` + Cupertino
  `WidgetStateProperty<MouseCursor>?` → package exposes the richer
  `WidgetStateProperty<MouseCursor>?` and the Material branch resolves at build time.
- Don't invent a third name unless both native names are bad. Pick one, document the mapping for the
  other side.
- If the 2 native parameters agree on both name and type (e.g. `activeTrackColor: Color?` on both
  sides), no mapping is needed and no row goes here.

### Why centralise

Per-field dartdoc handles the dev writing one `PlatformSwitch(activeThumbColor: …)` call. The table
is for the **maintainer**: when a Flutter SDK update renames a parameter, this is the canonical list
of fields whose mapping could silently break. Without it, a renamed underlying parameter slips
through as a runtime mismatch.

<a id="left-out-fields"></a>

### What a left-out field sends

A wrapper writes every argument, and Dart applies a default only to one that's left out. So the
package decides what each left-out field becomes, and it picks upstream's: the parameter's type,
its default, and what its `null` means. A widget set up plainly then acts like the plain upstream
widget. Where the 2 platforms' defaults disagree (`cursorRadius`), the field is nullable and `null`
gets each side its own.

Where upstream's default is a function it keeps private, like a text field's menu builder, the field
defaults to a hand-over: a package function that calls the plain widget's own,
`const TextField().contextMenuBuilder!(…)`, so `null` still turns the menu off. It switches on
`designLanguage`, which gives each look its own builder and lets the other look's build drop it
([AOT pruning](#aot-pruning-rules)).

A record is never absent: each `materialXxxData` and `cupertinoXxxData` defaults to its `const`
empty record. So a record left out and a field left out send the same thing, and a caller's own
`null` keeps the meaning upstream gives it.

Same everywhere first. A field that should do better than upstream, say by reading a theme that
upstream's default skips, is a change of its own, with its reason next to its row on the guard's
list.

**Enforcement:** the
[upstream-default guard](./test/guards/upstream_defaults.dart) follows each value the package
sends to an optional material_ui or cupertino_ui parameter back to the field's default, and fails
where that isn't upstream's own. A hand-over counts as the builder it calls, each arm only for its
own look. The package's own picks sit on its list, each with its reason. CI resolves the newest
material_ui and cupertino_ui, so a copy goes red on the first run after upstream moves. A value the
package builds in code, such as a closure or a widget, isn't checked. The same guard fails a record
parameter that can be null.

---

<a id="models-widgets-mirror-layout"></a>

## `lib/src/models/` mirrors `lib/src/widgets/`

- **Chosen:** the `models/` and `widgets/` trees use the same sub-categories (`dialogs/`,
  `interaction/`, `layout/`, `painting/`). Every `*_data.dart` lives in `models/<category>/` and
  every widget impl lives in `widgets/<category>/`: paired by name (`platform_button.dart` in
  `widgets/interaction/`, `platform_button_data.dart` in `models/interaction/`).
- **Why?** Each `*Data` record is conceptually a *parameter* of its widget, they ship together,
  version together, and break together. Co-locating them by category means a reader can navigate
  from a widget to its config classes (and vice versa) without grepping. The duplication of category
  names is intentional: it's the navigational handle.
- **Why 2 trees instead of one folder per widget?** Some categories (`dialogs/`) carry cross-cutting
  consts (`const_values.dart`) and standalone helpers that don't fit under a single widget. Keeping
  models and widgets in separate trees lets these helpers sit in `models/<category>/` where they
  belong (next to the data classes that consume them) without polluting the widget tree.
- **What this rules out:** dropping new widgets at the top of `lib/src/widgets/` or
  `lib/src/models/` (everything goes under a category), and inventing new category names for one-off
  widgets (pick the closest existing category, or open the question before introducing a new one,
  `interaction/` vs. `painting/` is not always obvious for visual-feedback widgets).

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

Release builds should carry only the look they show. `designLanguage` carries the same
`@pragma('vm:platform-const-if', !kDebugMode)` as `defaultTargetPlatform`, so AOT turns it into a
constant early, before it works out which code the app can reach. It's a getter, not a field: a
field keeps its first read, and debug builds would stop following
`debugDefaultTargetPlatformOverride`. Whether the other arm drops out depends on the dispatch's
shape:

| Pattern                                                                            | Prunes? | Why                                                                                                                                                                                                                                            |
|------------------------------------------------------------------------------------|---------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Inline `switch (designLanguage)`, one look per case                                | ✓       | The other arm goes, and so does everything only it builds ([cost](./doc/costs.md#design-language-pragma) if it didn't fold).                                                                                                                   |
| A `_` arm, `\|\|`, `when`, `==` or `if-case` on `designLanguage`                   | ✗       | AOT can't fold that shape early, so what the other arm builds stays. The AST lint fails it in `lib/src/`.                                                                                                                                      |
| `isMaterial` / `isCupertino`, read right in an `if`                                | ✓       | They carry the same pragma, so the `if` folds ([cost](./doc/costs.md#one-look-getters)). A getter on the value, like `designLanguage.isMaterial`, can't take the pragma, so the package ships none.                                            |
| `PlatformWidgetBase.build` calling `buildMaterial` / `buildCupertino`              | ✓       | The base's switch folds, and the other half goes, name and all ([cost](./doc/costs.md#base-dispatch)).                                                                                                                                         |
| Value selectors (`platformValue` and co)                                           | ✗       | Both values are built at the call site, before the selector picks one ([cost](./doc/costs.md#both-looks-in-one-call)).                                                                                                                         |
| A closure or tear-off passed as an argument (`PlatformWidget`, the lazy selectors) | ✗       | The tree-shaker counts every closure and tear-off as run, even one nothing calls ([source](https://github.com/dart-lang/sdk/blob/fa8c1270c374c1346931583a17c3b7f278d3822d/pkg/vm/lib/transformations/type_flow/summary_collector.dart#L1897)). |
| A function in a `*Data` record's default                                           | ✗       | The record's constant keeps it, and all it builds, though only one look reads the field. Its body switches on `designLanguage` ([cost](./doc/costs.md#plain-widget-read)).                                                                     |

### Internal rules the package follows

1. **`showPlatformXxx` functions switch on `designLanguage` first**, and each arm calls an internal
   helper for one look, so the other helper is unreachable.
2. **Widgets dispatch through `PlatformWidgetBase`.** See
   [`#platform-widget-base-hierarchy`](#platform-widget-base-hierarchy).
3. **`static const` defaults in `*Data` classes that name Cupertino types don't leak code.** AOT
   keeps them as metadata and drops them when unused
   ([measured](./doc/costs.md#cupertino-const-defaults)).

### Why the both-looks helpers are deprecated

`platformValue` and co, `PlatformWidget` and `PlatformWidgetBuilder` take both looks, and no helper
of that shape prunes (the 2 rows above). A switch keeps the arms just as inline, and a
`PlatformWidgetBase` subclass covers a widget you reuse ([how](./doc/design_language.md)).
`context.platformIcon` stays: it compiles to a constant, and the other look's glyphs don't ship.

### Why the `targetPlatform` shim was removed (v2.0.0 breaking change)

It re-exported `defaultTargetPlatform` for test seams and forward-compat nobody used, and put a
layer between callers and the folding pragma. Direct use costs nothing
([measured](./doc/costs.md#target-platform-shim)), so import `defaultTargetPlatform` from
`package:flutter/foundation.dart` instead. Its `isAndroid` / `isIOS` getters later went for
[`designLanguage`](#android-ios-only), since app code branches on the look, and `isIOS` picked the
wrong one on macOS.

### Enforcement: regression guards on every PR

1. **AST lint**, [`test/guards/aot_pruning.dart`](./test/guards/aot_pruning.dart),
   in `ci / Tests`. Fails if a call in `lib/src/` hands arguments to both a `material*` and a
   `cupertino*` parameter, the package's `*Data` records aside (a value selector, or a helper taking
   both builders), or reads `designLanguage` anywhere but a switch with one look per case, the usual
   ways dispatch slips.
2. **Size benchmark**, [`tool/check_size_regression.dart`](./tool/check_size_regression.dart) over
   [`tool/size_harness/`](./tool/size_harness/), in `size-regression.yml`. Builds the harness for
   Android and iOS, and fails once either keeps more of the look it doesn't draw than its budget at
   the top of the script. The harness touches every dispatch surface, so a leak the lint misses
   still trips it.

Raise a budget only when an SDK update grows its baseline, never to quiet a leak. A whole file that
a widget the package builds holds onto, like the Cupertino `.adaptive` arms of material_ui's `Radio`
and `Checkbox`, goes in that build's excluded files instead, with the widget named beside it.

---

<a id="two-entry-point-example"></a>

## Entry points in `example/`: `main.dart` and `main_go_router.dart`

- **Chosen:** the demo app under `example/lib/` ships 2 `main()` functions:
  - [`example/lib/main.dart`](./example/lib/main.dart), boots `PlatformApp` with a scaffold-managed
    tab structure (Catalog / Under the hood / About) where `PlatformTabScaffold` owns the
    selected-index state.
  - [`example/lib/main_go_router.dart`](./example/lib/main_go_router.dart), boots
    `PlatformApp.router` with `go_router`'s `StatefulNavigationShell`, where tab selection is driven
    by the router rather than the scaffold.
- **Why 2 entry points instead of one?** `PlatformApp` and `PlatformApp.router` are *both* part of
  the public API, and they exercise meaningfully different navigation invariants. A single entry
  point would force a choice between the router-less ergonomic demo and the router-integrated
  showcase. Shipping both as separate `main` files keeps the example honest about both modes.
  `flutter run -t lib/main.dart` and `flutter run -t lib/main_go_router.dart` pick between them.
- **What stays shared.** The `features/` tree, `features/core/data/constants/const_theme.dart`, and
  the feature view-models are reused across both entry points. Only the bootstrap and the
  `app/router/` subtree are router-specific. New features should work under both entry points where
  the navigation shape allows. `AppArgs.isUsingGoRouter`
  ([`example/lib/features/core/data/models/app_args.dart`](./example/lib/features/core/data/models/app_args.dart))
  carries which backend is active. The About tab surfaces it in its "This build" readout.
- **Verification implication.** When changing anything that touches `PlatformApp`,
  `PlatformTabScaffold`, or navigation state more broadly, run *both* entry points on both Android
  and iOS before claiming the change is done.
