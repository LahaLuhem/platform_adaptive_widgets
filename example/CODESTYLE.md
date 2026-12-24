Example-app code style. Library-package style lives in [`../CODESTYLE.md`](../CODESTYLE.md), project
facts and scope live in [`.ai/AGENTS.md`](./.ai/AGENTS.md).

Each heading below carries an explicit `<a id="…">` anchor. Link by anchor, not by heading text, so
renames don't break callers.

<!-- TOC start (generated with https://github.com/derlin/bitdowntoc) -->

- [MVVM architecture](#mvvm-architecture)
- [Reactivity (ValueNotifier-first)](#reactivity-valuenotifier-first)
- [Naming](#naming)
  - [Boolean fields, modal verbs](#boolean-fields-modal-verbs)
  - [Callback methods, view-event suffix](#callback-methods-view-event-suffix)
- [ViewModel member ordering](#viewmodel-member-ordering)
- [Separation of concerns](#separation-of-concerns)
- [Widget composition](#widget-composition)
  - [Native widget parameters](#native-widget-parameters)
  - [Spacing, rule of 8](#spacing-rule-of-8)
- [Playground knobs](#playground-knobs)
- [Async-action buttons](#async-action-buttons)
- [Routing, `go_router` integration](#routing-go-router-integration)

<!-- TOC end -->

> The demo code doesn't follow every rule below yet. New code does.

<a id="mvvm-architecture"></a>

## MVVM architecture

The example uses [pmvvm](https://pub.dev/packages/pmvvm),
`MVVM.builder(viewModel: …, viewBuilder: …)` binds a `ViewModel` to a `StatelessWidget` view. Each
feature is a pair: `lib/features/<feature>/<feature>_view.dart` +
`lib/features/<feature>/<feature>_view_model.dart`.

A feature without observable state, like `about/`, can be a view alone. When in doubt, add the VM.

---

<a id="reactivity-valuenotifier-first"></a>

## Reactivity (ValueNotifier-first)

All observable VM state is exposed as `ValueListenable<T>`, backed by a private `ValueNotifier<T>`.
Views subscribe via `ValueListenableBuilder`.

- **No `notifyListeners()`.** A method that changes state writes `_xNotifier.value = …`. Pmvvm is
  there for DI and lifecycle, not to trigger rebuilds.
- **Naming: `_xNotifier` for the private field, `xListenable` for the public getter.**

  ```dart
  final _gatedValueNotifier = ValueNotifier(true);

  ValueListenable<bool> get gatedValueListenable => _gatedValueNotifier;
  ```

  The suffixes show which side reads and which writes, and keep the 2 names apart.
- **Omit the obvious `<T>` on `ValueNotifier(…)`.** When the initial value pins the type, drop the
  explicit type argument (`ValueNotifier(false)`, `ValueNotifier(AxisDirection.left)`). Keep it only
  when the initial value is `null` and inference cannot recover the type
  (`ValueNotifier<Date?>(null)`, `ValueNotifier<TimeOfDay?>(null)`).
- **Group co-updated fields into one notifier with a record type.** Fields that are always written
  together share one `ValueNotifier<({…})?>`, so one update is one rebuild. Give the record a
  top-level `typedef`, or the getter fails the `library_private_types_in_public_api` lint.
- **Dispose every notifier in `dispose()`** before `super.dispose()`. The
  [`showcase_view_model.dart`](./lib/features/showcase/views/showcase_view_model.dart) models the
  pattern.
- **VM-internal state stays plain.** Fields no widget observes (subscriptions, thresholds) are plain
  Dart fields. Widget controllers (`TextEditingController`, `ScrollController`,
  `ExpansibleController`) are listenable already, so they're passed straight through. See
  [*Separation of concerns*](#separation-of-concerns) for what belongs on the VM vs. the view.

> **Exception: playground view-models.** One that drives a single preview from many knobs (the
> catalog's `property_editor/`) may use **private fields with getters**, changed by `on<Event>`
> methods that call `notifyListeners()`. That rebuilds only the demo's own small subtree, for far
> less code. Never a public mutable field, and the knobs stay plain controlled widgets (`value` +
> `onChanged`).

---

<a id="naming"></a>

## Naming

<a id="boolean-fields-modal-verbs"></a>

### Boolean fields, modal verbs

For boolean values and their derivatives (notifiers, listenables, getters), prefix the identifier
with a **modal verb** (`should`, `can`, `may`, `would`, `must`), so it reads as plain English.

- ★ Default to `should`, for user preferences and UI toggles.
- `can` for a capability, `may` for a permission, `would` for what an unrun branch would do.

| Bad                  | Good                                                                 |
|----------------------|----------------------------------------------------------------------|
| `acceptAny`          | `shouldAcceptAny`                                                    |
| `includeBogusTarget` | `shouldIncludeBogusTarget`                                           |
| `isRunning`          | (removed, view-local, [Async-action buttons](#async-action-buttons)) |

**`is` is fine for a fact that's no user toggle,** like `AppArgs.isUsingGoRouter`. `should` is what
the user *wants*, `is` is what the world *is*.

The field, its notifier and its getter all take the prefix. A callback like `onAcceptAnyToggled`
doesn't, since it names the event and matches the UI label.

<a id="callback-methods-view-event-suffix"></a>

### Callback methods, view-event suffix

VM methods invoked from the view are named **from the view's perspective**: what the user did, not
what the VM does in response. Pattern: `on<Event>` with a suffix matching the widget kind that
produced the event.

| Widget                                  | Suffix                 | Example                                       |
|-----------------------------------------|------------------------|-----------------------------------------------|
| Button (`onPressed`)                    | `Pressed`              | `onShowGeneralDialogPressed`                  |
| `SwitchListTile`                        | `Toggled`              | `onAcceptAnyToggled`                          |
| `Slider.onChanged`                      | `Changed`              | `onSliderChanged`                             |
| `Slider.onChangeEnd`                    | `Released`             | `onSliderReleased`                            |
| `DropdownButton` / `PlatformMenuPicker` | `Selected` / `Changed` | `onMethodSelected`, `onDirectionalityChanged` |
| `TextField.onChanged`                   | `Changed`              | `onSearchChanged`                             |
| `TextField.onSubmitted`                 | `Submitted`            | `onTextSubmitted`                             |

Avoid names like `setX`, `runX`, `commitX` or `forceX`, which say what the VM does inside.

**Named-arg style**: keep the parameter name on the call site when the type is bare-`bool` (and
elsewhere where `avoid_positional_boolean_parameters` would fire on the VM signature):

```dart
// VM
void onAcceptAnyToggled({required bool value}) =>
    _shouldAcceptAnyNotifier.value = value;

// View
onChanged: (value) => viewModel.onAcceptAnyToggled(value: value),
```

Keep a positional `bool` only when the method is a tear-off for a third-party widget's positional
callback, with an `// ignore: avoid_positional_boolean_parameters` saying so.

---

<a id="viewmodel-member-ordering"></a>

## ViewModel member ordering

Apply this ordering to every `ViewModel` subclass. It lets a reader scan dependencies → construction
→ state → lifecycle entry → reads → writes → teardown without backtracking.

1. **External-ref fields**: DI / services held by reference (the example has none today, but
   `AppArgs`-style args land here if introduced).
2. **Constructors**: unnamed first, then factories. Constructors assign to the external-ref fields.
3. **State fields**: notifiers, controllers, `late` connections, subscriptions. Static class-level
   constants live with this group at the top.
4. **`init()`**: pmvvm lifecycle entry. Sets up streams / triggers. Optional.
5. **Getters**: the `xListenable` getters and any other pure reads.
6. **Getter-like methods**: pure / near-pure reads expressed as methods (rare).
7. **Logic methods**: `on<Event>` handlers and complex orchestration. Simplest first if you can rank
   them. Otherwise grouped by feature.
8. **Private helpers**: anything `_` -prefixed, including static helpers at the end of this group.
9. **`dispose()`**: teardown, last. Dispose every notifier and every controller the VM owns, then
   call `super.dispose()`.

---

<a id="separation-of-concerns"></a>

## Separation of concerns

- **The view is agnostic to the VM's inner workings.** It reads VM state, invokes VM callbacks,
  renders widgets. It does NOT know *how* the VM implements an action, only *what event* it is
  reporting.
- **Widget-state holding domain input belongs on the VM.** `TextEditingController`,
  `ScrollController`, `FocusNode`, `ExpansibleController`: these carry user input the VM operates on
  (validates a URL, scrolls to an offset on save, expands / collapses on demand). The VM creates and
  disposes them. The view binds directly (`controller: viewModel.searchController`).
- **Widget-state describing pure UI presentation belongs on the view.** "This button is mid-async,
  show a spinner" is purely visual, no VM logic and no other widget consume it. Use `tap_debouncer`
  (via a shared async-button widget, see [*Async-action buttons*](#async-action-buttons)) so the
  view tracks its own in-flight gate. Don't add an `isRunning` field to the VM for it.

---

<a id="widget-composition"></a>

## Widget composition

<a id="native-widget-parameters"></a>

### Native widget parameters

When a widget exposes a native parameter for what you need, use it. Do not reinvent it with extra
children, padding wrappers, or string tricks.

- **`Row(spacing:)` / `Column(spacing:)` over interleaved `Gap` / `SizedBox`.** Use whenever the gap
  should be uniform between every adjacent child pair, including cases where some pairs are
  currently flush. Lean toward making the rhythm consistent.
- **`spacing:` over trailing whitespace in label strings.** A `Text('Label:  ')` with magic trailing
  spaces is a hack. `Row(spacing: 8, children: [Text('Label:'), …])` is the intended primitive.
- **`Gap` stays for `ListView` children** (no `spacing` parameter available) and for genuinely
  non-uniform sequences (e.g. a `Column` that interleaves `Divider`s where the
  spacing-around-divider differs from spacing-between-other-children).

```dart
// Prefer:
Column(
  crossAxisAlignment: .start,
  spacing: 8,
  children: [Text(...), PlatformProgressIndicator(...), _Detail(...)],
)

// Over:
Column(
  crossAxisAlignment: .start,
  children: [
    Text(...),
    const Gap(8),
    PlatformProgressIndicator(...),
    const Gap(8),
    _Detail(...),
  ],
)
```

<a id="spacing-rule-of-8"></a>

### Spacing, rule of 8

All spacing values (`Gap`, `spacing:`, `Padding`, `EdgeInsets`, margins) follow an 8-pixel grid.
This keeps the UI visually consistent and stops ad-hoc values from drifting in.

- **Default ladder: `8 → 16 → 24 → 32 …`**: multiples of 8 for any spacing ≥ 8.
- **Sub-8 escape hatch: `2`, `4`, `8`.** Used only when an 8-grid value would be too generous (tight
  typography, internal row padding, list-card vertical margin). Other sub-8 values (3, 5, 6, 7) are
  effectively never right.
- **`12` is rare** and almost always a sign of someone splitting the difference between 8 and 16.
  Convert to 8 or 16 unless there is a concrete reason 12 is required (a third-party widget pinning
  a specific dimension, alignment to an external mockup that itself is on a non-8 grid). When you
  keep a 12, drop a one-line `//` comment explaining why.
- **Card content `Padding`: `.all(16)`** by default, matches Material 3's standard content padding.
- **Card vertical margin in a list: `4`** is fine (8 total between cards). Horizontal margin: `16`
  for screen-edge inset.

When in doubt, prefer the smaller 8-grid neighbour over the larger sub-8 value. `8` over `4` for
breathing room, `16` over `12` for section separation.

---

<a id="playground-knobs"></a>

## Playground knobs

A knob shows only what it changes. One that changes nothing, or 2 values that draw the same, reads
as a bug in the widget under edit.

- **Put a knob in the group of the platform it changes.** A shared parameter that only one platform
  draws goes in that platform's group, like `actionKind` on the button card, which Material keeps
  plain.
- **Offer only the values that draw differently** in a state the playground can reach. Leave the
  rest out with a one-line reason at the call site, like `TextAlign.left`, which draws like `start`
  with no right-to-left.
- **Start a color knob unset**, with the "none" swatch (`ColorKnob.onCleared`), so the preview opens
  on the platform's own colors. A set color can hide the platform's look, like M3's disabled switch.
- **The disabled state comes from the Catalog's one Disable widgets bar action**, which each demo
  takes as `shouldEnable`. Wire every widget that can be disabled to it instead of giving its card a
  knob. A button that opens a dialog stays live, so what it opens can be seen disabled.

---

<a id="async-action-buttons"></a>

## Async-action buttons

Every async button in the example should wrap `tap_debouncer` (with `cooldown: Duration.zero`) in a
shared widget under `lib/features/core/widgets/async_icon_action_button.dart`. The wrapper:

- Locks the button while the work runs, and frees it the moment it's done.
- Shows the same busy state (spinner + busy label) in every feature.

```dart
AsyncIconActionButton(
  onPressed: viewModel.onRunCheckPressed,
  idleIcon: Icons.send,
  idleLabel: 'Run check',
  busyLabel: 'Running…',
)
```

It doesn't exist yet. The first feature that needs a busy state, like a network call, adds it and
moves the existing async buttons over.

Add a flexible (builder-based) variant only when a real non-icon caller appears.

---

<a id="routing-go-router-integration"></a>

## Routing, `go_router` integration

The router-flavoured entry point lives in [`lib/main_go_router.dart`](./lib/main_go_router.dart) and
binds to `PlatformApp.router`. Both entry points build their tabs from one enum:

- [`root_tab.dart`](./lib/app/root_tab.dart), each tab's label, icons, path and screen, in tab
  order. **Name a route by `RootTab.<name>.name`**, never a string literal. A new tab is one enum
  case, which both shells and the router pick up.
- [`app_router.dart`](./lib/app/router/app_router.dart), the `GoRouter` instance, with a
  `StatefulShellRoute` branch per tab.
- **`StatefulNavigationShell` owns tab selection** when running through go_router.
  `PlatformTabScaffold` binds to `navigationShell.currentIndex` and routes the tap through
  `navigationShell.goBranch`. Do not call `setState` on a parent or push a new route to switch tabs
  in this mode, go_router's branch-switching is the contract.
- **Features that demonstrate router-only flows** (sub-routes, deep links) gate their UI on
  `AppArgs.isUsingGoRouter`. The router-less `main.dart` passes `isUsingGoRouter: false`,
  `main_go_router.dart` passes `true`. The pattern keeps both entry points runnable without
  compile-time forking.
