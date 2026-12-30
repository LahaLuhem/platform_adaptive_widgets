How code, tests and prose in the package are written. [`.ai/AGENTS.md`](./.ai/AGENTS.md) has the
hard rules, [`APPENDIX.md`](./APPENDIX.md) the reasons, and
[`example/CODESTYLE.md`](./example/CODESTYLE.md) the demo app's own style.

<!-- toc -->
- [Type safety & nullability](#type-safety--nullability)
- [Naming](#naming)
- [Formatting](#formatting)
- [Constants & magic numbers](#constants--magic-numbers)
- [Class structure](#class-structure)
- [Platform-adaptive widget patterns](#platform-adaptive-widget-patterns)
  - [Subclass `PlatformWidgetBase`, override the 2 builders](#subclass-platformwidgetbase-override-the-2-builders)
  - [Field classification: functional vs visual](#field-classification-functional-vs-visual)
- [Idioms](#idioms)
  - [Static dot shorthands (Dart 3.10+)](#static-dot-shorthands-dart-310)
  - [Drop redundant `<Type>` on collection literals](#drop-redundant-type-on-collection-literals)
  - [`Row.spacing` / `Column.spacing` / `Wrap.spacing` over interleaved `SizedBox` gaps](#rowspacing--columnspacing--wrapspacing-over-interleaved-sizedbox-gaps)
  - [Enhanced enums for per-variant config](#enhanced-enums-for-per-variant-config)
  - [`Navigator.maybeOf` over `Navigator.of` for fire-and-forget pops](#navigatormaybeof-over-navigatorof-for-fire-and-forget-pops)
  - [Collection-for / collection-if over `Iterable.map(…).toList()`](#collection-for--collection-if-over-iterablemaptolist)
  - [Library pipeline methods over hand-rolled loops (for data manipulation)](#library-pipeline-methods-over-hand-rolled-loops-for-data-manipulation)
  - [`dart:async` `wait` extensions over static `Future.wait(...)`](#dartasync-wait-extensions-over-static-futurewait)
  - [`List.unmodifiable(…)` over `UnmodifiableListView(…)`](#listunmodifiable-over-unmodifiablelistview)
  - [`part` / `part of` only when structurally needed](#part--part-of-only-when-structurally-needed)
  - [A switch over an if/else chain, never over a single if/else](#a-switch-over-an-ifelse-chain-never-over-a-single-ifelse)
  - [`ValueNotifier` and `ValueListenableBuilder` over `setState`](#valuenotifier-and-valuelistenablebuilder-over-setstate)
- [Test style](#test-style)
  - [Conventions](#conventions)
- [Prose & voice](#prose--voice)
- [Comments & dartdoc](#comments--dartdoc)
  - [Every field gets a doc, from upstream first](#every-field-gets-a-doc-from-upstream-first)
  - [Link the M3 and HIG pages behind a widget](#link-the-m3-and-hig-pages-behind-a-widget)
  - [Wrap dartdoc past 100, not before it](#wrap-dartdoc-past-100-not-before-it)
  - [`@docImport` for dartdoc-only references](#docimport-for-dartdoc-only-references)
- [DCM rules](#dcm-rules)
- [Documentation conventions (Markdown)](#documentation-conventions-markdown)
<!-- tocstop -->

<a id="type-safety-nullability"></a>

## Type safety & nullability

- **Type-annotate every public symbol.** Locals can be inferred.
- **`final` by default for fields and locals.** Not for parameters, which a lint already keeps from
  being reassigned.
- **A value that can be missing is a `T?`.** `as T` on one fails lint.
- **Bind generics with `<T extends Object>`.** A bare `<T>` lets in `null` and `dynamic`. A call
  site that needs `null` writes `T?`. A bound widget can still wrap Flutter's bare ones, like
  `RadioGroup<T>`.

  ```dart
  class PlatformFoo<T extends Object> extends PlatformWidgetBase { … }

  // The exception, a modal's result, which can be void or null:
  Future<T?> openPlatformSheet<T>(…) { … }
  ```

- **Options to pick from are a `Set<T>`.** The type says they can't repeat, and a set keeps its
  order, which is the order on screen.
- **No Java ceremony.** No getter-only base classes, no factories, no interface per class. Mixins,
  sealed classes, records and extension types are welcome where they make things clearer.
  `PlatformWidgetBase` is the exception, since it holds the rule the package is built on.

---

<a id="naming"></a>

## Naming

- **Spell words out,** in code, comments, dartdoc and logs. What's obvious to you is a riddle to the
  next reader:

  | Don't write            | Write instead                          |
  |------------------------|----------------------------------------|
  | `cb`                   | `callback`, or what it does            |
  | `fn`                   | `function`, `handler`, or what it does |
  | `cfg`                  | `config`                               |
  | `idx`                  | `index`                                |
  | `tmp`                  | what it holds                          |
  | `req` / `res` / `resp` | `request` / `response`                 |
  | `ctx`                  | `context`                              |
  | `evt`                  | `event`                                |

  Known protocols and platforms stay (HTTP, DNS, iOS). So do `i` and `j` in a loop, `e` in
  `catch (e)`, `(a, b)` in a comparator, `x` and `y`, and `hh`/`mm` in a formatter.

- **A local's name ends in its type,** which Dart doesn't show outside an IDE. A value with a type
  of its own takes that name: `designLanguage`, not `look`. A bare `Data`, `Info` or `Result` says
  nothing. Method parameters do the same.

  ```dart
  // Prefer:
  final platformTheme = PlatformTheme.of(context);
  final selectedDirection = viewModel.directionalityListenable.value;

  // Over:
  final theme = PlatformTheme.of(context);
  final selected = viewModel.directionalityListenable.value;
  ```

  **Callback parameters don't,** since the call says their type. A single word does (`value`,
  `direction`), a single letter doesn't.

- **An unused closure parameter is `_`,** in dartdoc examples too: `builder: (_) => AlertDialog(…)`,
  or `(_, value, _)` with 2 of 3 unused.

- **Don't rename a callback parameter to avoid an outer one.** Dart takes the inner one, and a new
  name hints at a difference that isn't there.

  ```dart
  Widget build(BuildContext context) => Builder(
    builder: (context) => ColoredBox(color: PlatformTheme.of(context).primaryColor),
  );
  ```

  Rename it only when the body needs both, like a dialog's context and the screen's.

- **Widget files mirror class names.** `PlatformButton` lives in `platform_button.dart`, its
  records in `platform_button_data.dart`, both in `lib/src/interaction/button/`. DCM checks the
  first, [the parity guard](./APPENDIX.md#parity-guard) the second, and the folder follows
  [`APPENDIX.md#src-layout`](./APPENDIX.md#src-layout).

---

<a id="formatting"></a>

## Formatting

- **100 columns,** from the shared lints. `dart format` doesn't wrap comments, so that's by hand:
  [let the last word cross the line](#wrap-dartdoc-past-100-not-before-it). Don't touch other files
  only to re-wrap them.
- **Markdown stops at 100.** CI's rumdl fails any longer line, so there the word that would cross
  it moves down.
- **Blank lines separate the steps in a method:** guards, setup, the action, the end.
- **Prefer expression bodies** (`=>` for a single statement) and **single quotes**.

---

<a id="constants-magic-numbers"></a>

## Constants & magic numbers

- **A number, size, colour or duration in code gets a name that says what it means,** even if only 1
  place reads it. Curves and named colours have one already.
- **A public field's default stays in place,** like `maxWidth = 480`. The field names it, and the
  API docs show it as written.
- **The name is private, and sits in the class that reads it,** as a `static const`, like
  [the close button's](./lib/src/interaction/close_button/platform_close_button.dart). Above the
  classes it says several of them share it, or a function reads it. Generated files keep theirs
  there.
- **Files in a category share theirs through `internal/const_values.dart`,** like
  [the dialogs](./lib/src/dialogs/internal/const_values.dart).
- **It's public only when callers need it,** like the default locales an app adds its own to. In the
  next major, the public `kDefault…` names that only 1 file reads go back in place.
- **The [upstream-default guard](./test/guards/upstream_defaults.dart) checks a field's default by
  its value,** named or not.
- **A value that belongs to an enum's case lives on the enum**
  ([how](#enhanced-enums-for-per-variant-config)).

---

<a id="class-structure"></a>

## Class structure

- **Private constants, fields, constructors, then the rest.** Unnamed constructor first, then
  factories. Static helpers go last. The same goes for widgets, records and helper types.
- **`assert` for a caller's mistake, `throw` for what they can't know up front,** like a missing
  platform channel. A state upstream asserts on gets an `assert` on both looks, never a fallback of
  our own. If the other look supports it, upstream's own is enough.
- **Parameters that don't go together get an `assert`.** One that's silently dropped is a trap.

  ```dart
  const PlatformFoo({
    this.child,
    this.icon,
    this.label,
  }) : assert(
         (child != null) ^ (icon != null && label != null),
         'Provide either child OR (icon, label), not both, not neither.',
       );
  ```

  Better still, split the constructor, like `PlatformButton.icon`, so the wrong mix doesn't compile.
- **A value type gets a `toString` only when the package prints it,** in an error or a log.

---

<a id="platform-adaptive-widget-patterns"></a>

## Platform-adaptive widget patterns

[AGENTS](./.ai/AGENTS.md#the-widget-pattern) has the rules in short.
[`platform_close_button.dart`](./lib/src/interaction/close_button/platform_close_button.dart) is a
short widget to copy from.

<a id="paw-subclass-base"></a>

### Subclass `PlatformWidgetBase`, override the 2 builders

The 4 bases are in
[`platform_widget_base.dart`](./lib/src/foundation/platform_widget_base.dart):

| Base                             | Use when                                                       |
|----------------------------------|----------------------------------------------------------------|
| `PlatformWidgetBase`             | Leaf widget, no child slot, no separate inner-widget `key`.    |
| `PlatformWidgetKeyedBase`        | Leaf widget needing a `widgetKey` for the inner platform impl. |
| `PlatformWidgetBuilderBase`      | Wrapper widget with a required `child`.                        |
| `PlatformWidgetKeyedBuilderBase` | Wrapper widget needing both `widgetKey` and `child`.           |

```dart
class const PlatformFoo({super.widgetKey, super.key}) extends PlatformWidgetKeyedBase {
  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) => Foo(key: widgetKey);

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) => CupertinoFoo(key: widgetKey);
}
```

**Never override `build`.** The base picks the look there, and a widget that picks its own can drift
from the rest ([why](./APPENDIX.md#platform-widget-base-hierarchy)).

<a id="paw-field-classification"></a>

### Field classification: functional vs visual

[APPENDIX](./APPENDIX.md#field-classification) says which field goes where. In code:

- **Keep the shared fields in the same order** on the base and on both records, then the platform's
  own. A reader comparing the 3 then sees only real differences.
- **An item in a set has no record,** so a field for 1 platform sits on it flat, with the platform
  in its name: `PlatformChoice.materialIcon`.

---

<a id="idioms"></a>

## Idioms

<a id="static-dot-shorthands-dart-310"></a>

### Static dot shorthands (Dart 3.10+)

Use them wherever a parameter, return or variable gives the type:

- Enum values: `case .android`, `crossAxisAlignment: .start`, `emphasis: .high`.
- Constructors of value types: `padding: const .all(16)`, `margin: .zero`.
- A field's default: `this.direction = .horizontal`.

A constant without a type can't: `const kDefaultDirection = Axis.horizontal`.

Skip it where it hurts readability, as `.new(…)` mostly does. Then drop the type from the `show`
clause too, or analyze flags it.

<a id="drop-redundant-collection-literal-type-args"></a>

### Drop redundant `<Type>` on collection literals

When the slot gives the type, the prefix only repeats it:

```dart
// Prefer:
set.resolve({WidgetState.selected, if (!isEnabled) WidgetState.disabled})

// Over:
set.resolve(<WidgetState>{WidgetState.selected, if (!isEnabled) WidgetState.disabled})
```

Keep it where Dart would infer `dynamic`: an empty literal without a slot (`final xs = <Foo>[]`), or
a constant without a type (`const kDefault = <Never>{}`).

<a id="flex-spacing-over-sizedbox-gaps"></a>

### `Row.spacing` / `Column.spacing` / `Wrap.spacing` over interleaved `SizedBox` gaps

```dart
// Prefer:
Row(mainAxisSize: .min, spacing: 8, children: [icon, label])

// Over:
Row(mainAxisSize: .min, children: [icon, SizedBox(width: 8), label])
```

**Why.** The gap has 1 place, and re-ordering children moves no spacers.

**Doesn't apply** to gaps that differ, or that depend on a sibling's size.

<a id="enhanced-enums-for-per-variant-config"></a>

### Enhanced enums for per-variant config

When each value of an enum has its own colour, size or flag, it goes on the enum, not in a
`kDefault<Variant>Xxx` constant each:

```dart
// Prefer:
enum ChipDensity {
  compact(padding: 4),
  regular(padding: 8);

  final double padding;
  const ChipDensity({required this.padding});
}

padding: padding ?? density.padding,

// Over:
const kDefaultCompactChipPadding = 4.0;
const kDefaultRegularChipPadding = 8.0;
```

**Why.** A new value can't leave it out, the IDE shows it with the value, and no arm can take the
wrong constant.

**Only when it differs per value and the package reads it.** An enum that only names things, like
`PlatformActionKind`, stays plain. A shared one carries nothing for 1 platform:
`PlatformButtonEmphasis` leaves Cupertino's disabled colour to a `switch` in `buildCupertino`.

<a id="navigator-maybeof-over-of"></a>

### `Navigator.maybeOf` over `Navigator.of` for fire-and-forget pops

When a callback only closes something, like a dialog's button, use `Navigator.maybeOf`:

```dart
// Prefer:
onPressed: () => Navigator.maybeOf(context)?.pop(true),

// Over:
onPressed: () => Navigator.of(context).pop(true),    // throws without a Navigator
onPressed: () => Navigator.pop(context, true),       // the same, wrapped
```

**Why.** The route may be gone already, say after a 2nd tap or in a test that pumps the button
alone. Then there's nothing to close and nothing to report.

**Doesn't apply** to a `push`, where a missing `Navigator` is a setup bug you want to hear about, or
to `Navigator.maybePop`, which asks the route first.

<a id="collection-for-collection-if-over-iterablemaptolist"></a>

### Collection-for / collection-if over `Iterable.map(…).toList()`

In a widget tree a literal list with embedded control flow reads as data. A `.map(…).toList()` reads
as a pipeline that happens to produce data.

```dart
// Prefer:
children: [
  for (final dir in AxisDirection.values) DirectionTile(dir),
]

// Over:
children: AxisDirection.values.map((dir) => DirectionTile(dir)).toList(),
```

<a id="library-pipeline-methods-over-hand-rolled-loops"></a>

### Library pipeline methods over hand-rolled loops (for data manipulation)

[Collection-for](#collection-for--collection-if-over-iterablemaptolist) builds a literal. Filtering,
flattening or reducing data takes the SDK's own methods (`where`, `whereType`, `expand`,
`Set.difference`, `Map.fromEntries`):

```dart
// Prefer:
final missingFields = baseFields.difference(widgetFields);

// Over:
final missingFields = <String>{};
for (final field in baseFields) {
  if (!widgetFields.contains(field)) missingFields.add(field);
}
```

An empty collection that a loop fills is the tell.

- **The same check for each case** goes over a `Map` of the cases, as in
  [`data_widget_parity.dart`](test/guards/data_widget_parity.dart), not in a copied loop.
- **Stay lazy.** No `.toList()` out of habit. Call it when an API wants a `List`, or when it's read
  more than once, since each read runs the chain again. `growable: false` if nothing changes it.

<a id="dartasync-wait-extensions-over-static-futurewait"></a>

### `dart:async` `wait` extensions over static `Future.wait(...)`

`(f1, f2).wait` for a fixed number of futures, `iterable.wait` for any number. Their
`ParallelWaitError` keeps the results of those that did work.

<a id="listunmodifiable-over-unmodifiablelistview"></a>

### `List.unmodifiable(…)` over `UnmodifiableListView(…)`

For exposing a collection nobody should change, `Set` and `Map` included. It copies, where a view
still shows every change its owner makes.

A view only saves the copy when the data never changes and is read once. Say so at the call site.

<a id="part-part-of-only-when-structurally-needed"></a>

### `part` / `part of` only when structurally needed

For sealed cases across files, and for generated code. Not to organise files: a part hides its
imports and shares private names.

<a id="switch-over-if-else-chains"></a>

### A switch over an if/else chain, never over a single if/else

A switch reads nicer than a chain of `if` / `else if` on one value. A single either/or stays an
`if`, or a conditional when it picks a value.

```dart
// Prefer:
final label = switch (actionKind) {
  .normal => 'Save',
  .delete => 'Delete',
  .discard => 'Discard',
};
DesignLanguage get designLanguage =>
    defaultTargetPlatform == .iOS || defaultTargetPlatform == .macOS ? .cupertino : .material;

// Over:
final label = actionKind == .normal ? 'Save' : actionKind == .delete ? 'Delete' : 'Discard';
DesignLanguage get designLanguage {
  switch (defaultTargetPlatform) {
    case .iOS || .macOS:
      return .cupertino;
    case _:
      return .material;
  }
}
```

**Why.** A switch lines the cases up where a chain buries them, but for one either/or it's just
ceremony.

**Except** a `designLanguage` branch that builds a look's own widget. Only a switch with one look
per case drops the other look early ([why](./APPENDIX.md#aot-pruning-rules)).

<a id="valuenotifier-over-setstate"></a>

### `ValueNotifier` and `ValueListenableBuilder` over `setState`

Keep a widget's changing state in a `ValueNotifier`, named `_xxxNotifier`, read it through a
`ValueListenableBuilder`, and dispose it with the state.

**Why.** The builder shows what depends on the value, and only that part rebuilds.

---

<a id="test-style"></a>

## Test style

Tests split by kind, a folder each under `test/`. The unit and widget tests mirror `lib/src/`.

- **One test file per library,** `part`s included. A file with no behaviour (a typedef, an enum, a
  plain value) gets none. Neither does a helper whose callers' suites already cover it. A widget
  that only passes its settings on gets 1 scenario, that it works, since
  [a guard](./APPENDIX.md#lost-settings-guard) checks the settings.
- **A scenario lives with the library that owns its rule.**
- **A library too big for one file gets a folder of its name,** one file per behaviour.
- **A rule several widgets share gets its own file** in the folder over them, like
  `interaction/select_lists_test.dart`. For every widget that's the kind's root, like
  `widget_tests/disabled_state_test.dart`, which finds its widgets by reading `lib/src`.

The 3 kinds:

- **`unit_tests/`**: pure logic in `bdd_framework`, its parameter matrix as `.example(val(...))`
  rows.
- **`widget_tests/`**: `bdd_framework`'s widget runner, `Bdd(feature).scenario(...)` ended by
  `.runWidgets` or `.runOutlineWidgets` from `test/support/platform_scenario.dart`, which make an
  example row per platform since the runner takes no `variant:`. Scenarios run on a phone, as
  Android and iOS (`bothPlatforms`). `androidOnly` and `iosOnly` are for what only one look's code
  does. Code no look owns, like an assert that runs before the look is picked, runs once as
  `androidOnly`, since its iOS row would only ever go red with the Android one.
- **`guards/`**: rules over the code itself, a file each. The AST guards run from
  `guards_test.dart`, so they share one analysis of `lib/` from `test/support/lib_src/`. A guard
  that reads only lines, like `doc_example_guard_test.dart`, runs on its own. A guard says what's
  wrong. What finds it goes in `guards/readers/`, once it's more than a small visitor.

Assert with `checks`, evaluating finders: `check(find.text(...).evaluate()).length.equals(1)`.
Pump a fixed number of frames, never `pumpAndSettle`, which hides in-between states like a sheet
halfway up: `pumpTransition` for a route or menu, `pumpThrough` for anything longer. Never call
`ensureSemantics` either, since every widget test already has semantics on. A guard fails both.
Cover the failure paths too.

**Widget tests share one harness,** the `test/support/support.dart` barrel. Check it before writing
a helper. A suite's `_pump*` wrapper only adds that suite's setup, and a helper stays in its suite
until a 2nd one needs it.

**Flutter's leak tracker runs on every widget test,** from
[`flutter_test_config.dart`](./test/widget_tests/flutter_test_config.dart). When only a file's
`(tearDownAll)` fails, something was left undisposed. The error names it, and the test that made it.

<a id="test-conventions"></a>

### Conventions

- **Test the package, not its dependencies.** What Flutter, material_ui or cupertino_ui does by
  itself (a sheet's drag, a wheel's physics) is theirs to test. Test what the package adds.
- **A test pins a behaviour a user would agree with.** A value that only carries it (a default, a
  log line) isn't one: compare with its source or the state before.
- **A guarantee the design rests on counts too,** like a release build dropping the unused look.
- **One check, one scenario.** A check another scenario makes goes, one 2 scenarios share gets its
  own, and each example row takes a branch no other row does.
- **A spec that's a table goes in as the examples,** a row each, so a change to it starts as a red
  cell. Only what the table says: rules that hold for every row keep their own scenarios.
- **Assert what the user gets, not the string,** unless 2 messages on one screen mean different
  things.
- **Prove a regression test fails:** break what it guards, watch it go red, put it back. For a
  "nothing happened" check, break the mechanism itself.
- **`// coverage:ignore-*` only marks code no test can usefully reach.** Its reason goes on a `//`
  line above, since text after the marker switches it off.

---

<a id="prose"></a>

## Prose & voice

**Read <https://noslopgrenade.com/> before writing any prose here.** Open it, don't cite it from
memory. It is short and it carries the examples and the intent behind every line below.

Covers every surface a person reads: dartdoc, comments, READMEs, APPENDIX entries, commit messages,
PR and issue bodies.

- Keep it trimmed and compacted to reduce noise. Brief, concise, succinct. No over-explaining.
- Comment at the call site, rather than a preamble wall-of-text.
- No need to document what can easily be gleaned from the sites. Also reduces drift risk.
- Use the Markdown features that improve readability: subsection layout, tables, (un)ordered lists,
  show-hide sections.
- Prefer not using technical buzz-words, use ELI18 level instead.
- No AI-tell-tale signs like em-dashes, `;` and others.
- Numbers as numerals, not words: `1`, `2`, `1st`, `2nd`. "one" stays where it means single or sole,
  and "first" where it means earliest rather than a position.
- Keep the tone informal and light. Give it a natural flow.

---

<a id="comments-dartdoc"></a>

## Comments & dartdoc

Public symbols carry `///` dartdoc that explains *why*, not *what*, types already carry the *what*.

**Aim for 1 or 2 lines.** A decision a reader would question is worth one more. Restating the
signature isn't, and longer reasons go in [`APPENDIX.md`](./APPENDIX.md) behind a pointer. Extra
lines bury the comment that matters, so trim the neighbours when you edit a file.

### Every field gets a doc, from upstream first

`public_member_api_docs` covers every public field, the ones a primary constructor declares included
since Dart 3.14. Take a field's doc from the first of these that fits:

1. **The upstream template.** When the parameter the field feeds has a `{@template}`, the doc is its
   `{@macro}`, which dartdoc and IDE hovers expand.
2. **A link to the upstream member,** when it has none. A field that feeds both looks links both. If
   only one look's parameter has a template, its macro comes first and a link covers the other.
3. **A line of our own,** when nothing upstream fits: a parameter of an upstream function, a concept
   only this package has, or a default the package picks itself (`_ownPicks` in the
   [upstream-default guard](./test/guards/upstream_defaults.dart)). The 1 or 2 line aim above holds.

```dart
/// {@macro material_ui.appbar.elevation}
final double? elevation,

/// Forwards to [Switch.value] on Material and [CupertinoSwitch.value] on Cupertino.
final bool value,
```

**Why.** Upstream already says what each parameter does, and a field left out sends upstream's own
default ([`APPENDIX.md#left-out-fields`](./APPENDIX.md#left-out-fields)), so that text stays true
here. A macro or a link points at it instead of copying it, so nothing drifts, and a broken one
fails CI: dartdoc warns on an unknown macro, `comment_references` on a dead link.

A link into a package the file doesn't import goes through
[`@docImport`](#docimport-for-dartdoc-only-references). An upstream template can name a member the
class lacks, which dartdoc flags as an unresolved reference, so that field takes the link instead.

A public class's primary constructor needs its own doc too, hung on its `this;` body.

### Link the M3 and HIG pages behind a widget

Every public `PlatformXxx`, `showPlatformXxx` and `openPlatformXxx` dartdoc ends its prose with a
`Guidelines:` line linking the M3 and HIG pages for what it maps to. A deprecated one points at its
replacement instead. A claim about one platform in the text above (a default, a "prefer X on iOS")
links its own section inline. Link, don't quote. HIG links take a section anchor
(`#Best-practices`). M3 pages have no stable anchors, so link the page's tab (`/guidelines`,
`/accessibility`).

```dart
/// iOS has no toast, so prefer showing the change itself
/// ([HIG feedback](https://developer.apple.com/design/human-interface-guidelines/feedback#Best-practices)).
///
/// Guidelines: [M3 snackbar](https://m3.material.io/components/snackbar/guidelines),
/// [HIG feedback](https://developer.apple.com/design/human-interface-guidelines/feedback).
```

**Why.** The pairing and every call in it can be checked at the source in one click, and a link
can't drift the way a paraphrase does.

**How to apply.** Docstrings get their links when they're written or next touched, so an untouched
widget picks them up with the first issue that changes its file.

### Wrap dartdoc past 100, not before it

Fill a `///` line until a word takes it to or past column 100, keep that word on the line, then
wrap. Lines therefore end up slightly over 100 rather than short of it. `dart format` never rewraps
comments, and `lines_longer_than_80_chars` is `ignore`d in the shared lints, so nothing fights this.

Never break inside a backtick span, since the code then straddles 2 lines in source even though
Markdown still renders it.

### `@docImport` for dartdoc-only references

A symbol that only a `[Name]` in dartdoc needs takes a `@docImport`, above `library;`. A plain
`import` would make it a real dependency:

```dart
/// @docImport '/src/layout/app/platform_app.dart';
library;

import '/src/layout/scaffold/platform_scaffold_data.dart'; // Real code import.
```

---

## DCM rules

`dcm analyze` checks these, `dart analyze` and CI don't. What each one means is at
[dcm.dev/docs/rules](https://dcm.dev/docs/rules), this is only what we do about it.

**We're on DCM's Free plan, which skips a rule's options without a word,** `exclude` and `severity`
included. On and off do work, for one folder too, through an `analysis_options.yaml` in it like
[the tests'](./test/analysis_options.yaml).

- **`no-empty-block`**: call [`noop`](./lib/src/utils/internal/noop.dart), or its
  [test twin](./test/support/noop.dart), instead of adding another ignore.
- **`newline-before-return`**: applies to a block-final `return` whose previous sibling is some
  other statement. Inline guards like `if (cond) return;` need no blank line.
- **`prefer-commenting-analyzer-ignores`**: every `// ignore:` needs a `//` explanation next to it.
  Dartdoc above the line does not count, the rule wants a plain comment.
  **Keep the reason to one line**, saying why the lint is wrong here and nothing else. A
  `// ignore:` binds to the next line only, so a diagnostic on an argument inside a multi-line call
  needs one `// ignore_for_file:` rather than a directive per argument. Use that only then: DCM
  flags an `// ignore:` that suppresses nothing, but never an `// ignore_for_file:`.
- **`prefer-match-file-name`**: ignored on the class in a data file, which holds a record per look,
  and in a file named after its function.
- **`avoid-returning-widgets`**: allowed, but each occurrence needs an `// ignore:` with a reason.
  If the helper is reused or appears twice, make it a `StatelessWidget` instead.
- **`prefer-correct-edge-insets-constructor`**: take the simplest constructor that fits, even for a
  value copied from upstream.

---

<a id="documentation-conventions-markdown"></a>

## Documentation conventions (Markdown)

- **Say a fact once, and link to it.** Versions, lint lists, folder contents and counts have a home
  already, and nothing fails when a copy of one goes stale.
- **No dates.** Git has them.
- **Link a file, don't only name it.** rumdl fails on a link to a file or a heading that's gone.
- **Rules go in AGENTS, their reasons in [`APPENDIX.md`](./APPENDIX.md).**
- **An `<a id="…">` goes above a heading that code comments link to,** so a rename doesn't break
  them: nothing checks those. Everywhere else, link the heading itself.
- **rumdl checks the contents lists** between `<!-- toc -->` and `<!-- tocstop -->`. This prints a
  file with its list put right:

  ```bash
  docker compose -f .github/compose.yaml run --rm -T lint rumdl fmt - < README.md
  ```

- **Plain `flutter` and `dart` in commands,** never `fvm flutter`. `.fvmrc` is the pin, and what
  reads it is up to each of us.
