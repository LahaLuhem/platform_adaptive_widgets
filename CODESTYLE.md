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

- **Type-annotate every public symbol.** Inference is fine on locals. Public surfaces are not the
  place to rely on inference.
- **`final` by default for fields and locals.** Parameters are *not* required to be `final`:
  `avoid_final_parameters` allows mutation-shaped parameters, and `parameter_assignments` forbids
  the actual bad behaviour (mutating a parameter inside the body).
- **Nullability is explicit.** Use `T?` everywhere a value can be missing.
  `cast_nullable_to_non_nullable` is on, `as T` on a `T?` will fail lint.
- **Constrain generic type parameters to `<T extends Object>` by default.** Unbounded `<T>` lets
  `null` and `dynamic` satisfy `T`: the same failure modes the explicit-nullability rule and the
  [`dynamic`-escape-hatch ban](./.ai/AGENTS.md#hard-rules) guard against elsewhere. Bind to `Object`
  so the type system enforces "some real value, not null". If a particular call site needs `null`,
  the call site spells it as `T?` and the binding stays put.

  Exception: when `T` flows directly into an external library API that itself uses unbounded `<T>`
  *and* relies on `null` as a sentinel `T` value, e.g. a dialog helper that pops with
  `context.pop()` (a `T = void` / null result for "dismissed without a value"). In those cases,
  leave `<T>` raw so callers can instantiate it with `void` / a nullable type. Don't reach for the
  exception speculatively, bind by default, loosen only when a real call site demands it.

  ```dart
  // Prefer:
  class PlatformFoo<T extends Object> extends PlatformWidgetBase { … }

  // Over:
  class PlatformFoo<T> extends PlatformWidgetBase { … }

  // Exception (a modal's result type may be null / void):
  Future<T?> openPlatformSheet<T>(…) { … }
  ```

  Bounded `T` is a subtype of unbounded `T` in parameter positions, so wrapping Flutter's raw-`<T>`
  widgets (e.g. `RadioGroup<T>`, `RadioListTile<T>`) with a `<T extends Object>`-bound package
  widget is type-safe, the bound narrows the accepted set. The upstream's looser slot still accepts
  the narrower value.
- **Options to pick from are a `Set<T>`.** The type says they can't repeat, and a set keeps its
  order, which is the order on screen.
- **No Java ceremony.** No getter-only abstract base classes, no `AbstractFooFactory`, no
  interface-per-class. Use mixins / sealed classes / records / extension types where they add
  clarity, not weight. The `PlatformWidgetBase` hierarchy is the legitimate exception, it encodes
  the dispatch invariant that defines the package.

---

<a id="naming"></a>

## Naming

- **Prefer abbreviations over initialisms for domain terms.** In code, comments, dartdocs, and log
  messages alike, expand. Widely-known protocol initialisms (HTTP, DNS, TCP, TLS, …) and
  platform-name initialisms (iOS, OS) stay as-is. Novel project terms get spelt out. The
  general-programming initialisms below also expand, shorthand that's "obvious" to the author is
  opaque to the next reader and indistinguishable from a typo:

  | Don't write            | Write instead                                                                                                     |
  |------------------------|-------------------------------------------------------------------------------------------------------------------|
  | `cb`                   | `callback` (with the type-suffix rule below: `<context>Callback` if shared scope makes bare `callback` ambiguous) |
  | `fn`                   | `function` / `handler` / spell out the semantic role                                                              |
  | `cfg`                  | `config`                                                                                                          |
  | `idx`                  | `index` (loop counters keep `i` / `j` per genre convention. See local-variable rule)                              |
  | `tmp`                  | `temporary` / a name describing what it actually holds                                                            |
  | `req` / `res` / `resp` | `request` / `response`                                                                                            |
  | `ctx`                  | `context` (Flutter's `BuildContext` arg stays `context` by convention)                                            |
  | `evt`                  | `event`                                                                                                           |

  This rule binds *every* identifier, fields, locals, parameters, pattern bindings
  (`switch (x) { final cb => … }` is **out**, spell it). The only carve-outs are the genre
  conventions: single-letter loop counters (`i`, `j`), `e` in `catch (e)`, `(a, b)` in symmetric
  comparator pairs, `x`/`y` for coordinates.

- **Local-variable names carry a concise type-suffix.** Dart is strongly typed, but a reader without
  IDE inlay-hints can't see the inferred type, the *name* has to do that work. Suffix a local with
  what it *is* so the next reader doesn't have to scroll back to the assignment (or install a
  plugin) to recover the type. **Callback parameters** are exempt and stay single-word (`value`,
  `direction`, `selectedDate`), since the enclosing call site already pins the type. Single-letter
  callback params are out, *except* symmetric pair-wise params in comparators / reducers where
  `(a, b)` is the genre convention. Regular method parameters follow the local-variable rule, not
  the callback exemption. **When a domain type exists, the suffix is the type name**,
  `cupertinoButtonData` (not `cupertinoData`), `designLanguage` (not `look`),
  `tabDestinations` (not `destinations`). Generic suffixes (`Data`, `Info`, `Result`) lose the
  disambiguation the rule is meant to provide.

- **Unused closure parameters take the discard `_`, not a real name.** Don't declare an identifier
  you don't reference, `_` makes the unused-ness immediate and removes a name the reader otherwise
  has to mentally scan the body for.

  ```dart
  // Prefer:
  builder: (_) => AlertDialog(...)
  onPressed: (_) => doSomething()
  builder: (_, value, _) => Text('$value')              // ValueListenableBuilder, two of three unused

  // Over:
  builder: (ctx) => AlertDialog(...)                    // ctx never referenced
  builder: (context, value, child) => Text('$value')    // context + child never referenced
  ```

  Applies in dartdoc examples too, `(_)` is the idiomatic Dart form and users copy-pasting will
  inherit it. If a reader needs the context they can rename `_` at the call site. Multiple discards
  in one signature are written as `_` each (Dart permits the repetition for positional discards in
  records and patterns. Same in parameter lists).

  **Doesn't apply** to genre-conventional single-letter names that are intentionally short (`i`/`j`
  in counters, `e` in `catch (e)`), those stay as their letter even when unused locally. The rule
  targets *unused multi-letter declarations*.

- **Don't rename callback params to disambiguate from a same-named outer-scope variable.** Dart's
  lexical scoping always picks the innermost binding, there's no ambiguity for the *compiler*, and a
  reader who knows the scoping rule sees the intent immediately. Renaming (`(dialogContext) => …`,
  `(innerContext) => …`, `(buildContext) => …`) signals to the next reader that the new name carries
  a distinction worth tracking, when in fact it carries none.

  ```dart
  // Prefer:
  Widget build(BuildContext context) => Builder(
    // The inner one shadows the outer one, which is fine.
    builder: (context) => ColoredBox(color: PlatformTheme.of(context).primaryColor),
  );

  // Over:
  Widget build(BuildContext context) => Builder(
    builder: (innerContext) => ColoredBox(color: PlatformTheme.of(innerContext).primaryColor),
  );
  ```

  **The legitimate exception** is when the closure body needs to reference *both* the inner and
  outer same-named variable, e.g. the closure receives the dialog's context but also needs the
  surrounding screen's context for a `ScaffoldMessenger` call. Then renaming the inner
  (`(dialogContext) { … context …; … dialogContext …; }`) is the only way to keep both reachable. If
  you only ever reference the closure's value, keep the canonical name.

  Document the semantic distinction (which-context-is-which) in the **dartdoc on the callback**, not
  in the parameter name, that's where future readers go looking for the answer anyway.

  ```dart
  // Prefer:
  final platformTheme = PlatformTheme.of(context);
  final selectedDirection = viewModel.directionalityListenable.value;

  // Over:
  final theme = PlatformTheme.of(context);
  final selected = viewModel.directionalityListenable.value;
  ```

  Strong format-string conventions (`hh`/`mm`/`ss` in a timestamp formatter, etc.) override this,
  the rule targets *type ambiguity*, not all short names.

- **Widget files mirror class names.** `PlatformButton` lives in `platform_button.dart`, its
  records in `platform_button_data.dart`, both in `lib/src/interaction/button/`. DCM checks the
  first, [the parity guard](./APPENDIX.md#parity-guard) the second, and the folder follows
  [`APPENDIX.md#src-layout`](./APPENDIX.md#src-layout).

---

<a id="formatting"></a>

## Formatting

- **Wrap text-file content at 100 columns.** `formatter.page_width: 100` in the shared lints is
  authoritative for Dart code. Markdown and **dartdoc comments** follow the same cap by hand, since
  `dart format` does *not* reflow comment prose.
- **Don't squash prose to fit the cap.** For dartdoc and comments the 100 is a guide, not a hard
  stop: let the line run to the end of the word that crosses it, then break. Re-wrapping a paragraph
  so every line lands just under 100 churns the diff and reads worse than one slightly-long line. A
  `///` block hand-wrapped at 70 columns is the opposite problem and is invisible to the formatter,
  so widen those opportunistically when you're already editing the block. Don't churn unrelated
  files just to re-wrap them.
- **Markdown stops at 100.** CI's rumdl fails any longer line, so there the word that would cross
  it moves down.
- **Blank lines separate logical chunks within a method.** Group guard checks, setup, the main
  action, and finalisation with one blank line between groups. Lets readers scan past chunks they
  don't need without re-parsing them line-by-line.
- **Prefer expression bodies** (single-statement methods write as `=>` returns) and
  **single quotes** (`prefer_single_quotes`).

---

<a id="constants-magic-numbers"></a>

## Constants & magic numbers

- **A number, size, colour or duration in code gets a name that says what it means,** even if only 1
  place reads it. Curves and named colours have one already.
- **A public field's default stays in place,** like `maxWidth = 480`. The field names it, and the
  API docs show it as written.
- **The name is private, next to what reads it,** like `_kCupertinoCloseButtonDiameter`. Files in a
  category share theirs through `internal/const_values.dart`, like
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

- **Any class with fields and constructors: fields → constructors → other members.** Lets a reader
  scan the state shape first, then how to construct it, then how to use it. Within constructors,
  unnamed first, then factories. Static helpers go after the methods. The same goes for widgets,
  records and helper types.
- **`assert` for dev-time errors, `throw` for runtime ones.** Constraints a caller can see violated
  during development (negative number where non-negative is required, empty list where non-empty is
  expected, etc.) belong in `assert`: stripped in release mode, zero runtime cost. Reserve `throw`
  and `Exception` for genuine runtime conditions the caller cannot guarantee at compile/dev time,
  like a missing platform channel. A state upstream asserts on gets an `assert` on both looks,
  never a fallback of our own. If the other look supports it, upstream's own is enough.
- **Enforce constructor invariants with `assert(condition, message)` in the initializer list, not by
  silently accepting params and ignoring them downstream.** When 2 parameters are mutually exclusive
  (only one of `child` / `icon`+`label` should be set), or one parameter is only meaningful when
  another is set (`appBarListenable` only reruns an `appBarBuilder`), say so loudly at construction
  time:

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

  **Why.** A param that gets silently dropped is a footgun: the user sets it, reads the dartdoc once
  to confirm it's wired, and never realises the value isn't reaching the underlying widget. An
  `assert` fires the first time the invalid combination runs in debug mode, with a message pointing
  at the fix.

  **Prefer compile-time exclusivity when feasible.** If the invariant can be encoded by splitting
  into constructors (`PlatformButton(...)`, `PlatformButton.icon(...)`,
  `PlatformButton.iconOnly(...)`), do that, the type system enforces it without any runtime check at
  all. Reach for `assert` when the invariant can't be expressed in the constructor signature
  (cross-parameter conditions, value-range checks, Iterable-length constraints, etc.).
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

Use static dot shorthands wherever the context type is known. They resolve from the parameter /
return / variable type, not from inference of arbitrary expressions. Drop the leading type name in
*all* of these positions, not just the obvious enum case:

- Enum values in patterns and arg slots: `case .android => buildMaterial(context)`,
  `crossAxisAlignment: .start`, `mainAxisSize: .min`, `mainAxisAlignment: .center`.
- Named constructors when the return / context type pins it: inside
  `Widget buildMaterial(BuildContext context)`, write `return .center(child: …)` rather than
  `return Center(child: …)` *only* when the static factory delegates through the param type. In
  practice, prefer it on `EdgeInsets`-typed parameters (`padding: const .all(16)`,
  `padding: const .symmetric(horizontal: 12, vertical: 4)`, `margin: .zero`), `Alignment` slots, and
  similar value types.
- This package's own enums and data records: `emphasis: .high`, `actionKind: .delete`,
  `cupertinoButtonData: CupertinoButtonData(padding: .zero)`.
- **Constructor field defaults**: when the field's declared type pins the context, the default
  literal drops its prefix:

  ```dart
  final Axis direction;
  final DragStartBehavior dragStartBehavior;
  const Foo({
    this.direction = .horizontal,            // not Axis.horizontal
    this.dragStartBehavior = .start,         // not DragStartBehavior.start
  });
  ```

  Top-level / `static const` initializations are the exception, without an explicit type annotation
  on the LHS, Dart infers the constant's type from the RHS, so the prefix has to stay
  (`const kDefaultDirection = Axis.horizontal;` cannot become `= .horizontal` without also writing
  `const Axis kDefaultDirection`, which adds more noise than it removes).

Skip when it hurts readability. `.new(…)` for unnamed constructors typically does, as do cases where
the surrounding context type isn't obvious without re-reading.

After dropping a fully-qualified prefix, the type name often disappears from the file entirely,
remove it from any `show` clauses too. Re-running analyze surfaces `unused_shown_name` warnings for
orphaned ones.

<a id="drop-redundant-collection-literal-type-args"></a>

### Drop redundant `<Type>` on collection literals

When the surrounding context already pins the element / key / value type of a list, set, or map
literal, most often a parameter slot or assignment target, the explicit `<Type>` prefix is dead
weight:

```dart
// Prefer:
set.resolve({WidgetState.selected, if (!isEnabled) WidgetState.disabled})

// Over:
set.resolve(<WidgetState>{WidgetState.selected, if (!isEnabled) WidgetState.disabled})
```

The parameter slot here is `Set<WidgetState>`, so Dart infers the literal's element type. The
explicit prefix duplicates information the call site already has. Combines well with
[Static dot shorthands](#static-dot-shorthands-dart-310), once the literal's element type is
inferred, the elements themselves often dot-shorthand: `{.selected, if (!isEnabled) .disabled}`.

Keep `<Type>` when inference would otherwise fall back to `dynamic`:

- **Empty literals without a slot.** `final xs = <Foo>[];`: the local has no context, so `[]` infers
  `List<dynamic>`. The annotation is doing real work.
- **Top-level / `static const` initialisers without a type annotation on the LHS.**
  `const kDefault = <Never>{};` typed as `Set<Never>` (covariantly assignable to any `Set<T>`) needs
  the explicit `<Never>`: `const kDefault = {}` infers `Map<dynamic, dynamic>` and breaks.

<a id="flex-spacing-over-sizedbox-gaps"></a>

### `Row.spacing` / `Column.spacing` / `Wrap.spacing` over interleaved `SizedBox` gaps

Use the flex widgets' `spacing` parameter rather than interleaving `SizedBox` between every pair of
children.

```dart
// Prefer:
Row(mainAxisSize: .min, spacing: 8, children: [icon, label])

// Over:
Row(mainAxisSize: .min, children: [icon, SizedBox(width: 8), label])
```

**Why.** `children` stays about content and the gap lives on the parent. The interleaved form ties
each gap to a list position, so re-ordering children means re-positioning spacers, and it hides
whether the spacing is uniform.

**Doesn't apply.** Gaps that differ between pairs, or that depend on a sibling's resolved size. Use
explicit `SizedBox` there, or group children into their own evenly-spaced `Row` / `Column`.
<a id="enhanced-enums-for-per-variant-config"></a>

### Enhanced enums for per-variant config

When a variant enum's values each carry a piece of configuration that diverges *per value*, a
default colour, a size, a layout-direction flag, attach the data to the enum via Dart 3's
enhanced-enum syntax. Don't define parallel top-level `kDefault<Variant>Xxx` constants that the
build site has to branch on.

```dart
// Prefer:
enum ChipDensity {
  compact(padding: 4),
  regular(padding: 8);

  final double padding;
  const ChipDensity({required this.padding});
}

// Build site:
padding: padding ?? density.padding,

// Over:
const kDefaultCompactChipPadding = 4.0;
const kDefaultRegularChipPadding = 8.0;

enum ChipDensity { compact, regular }

// Build site:
        .compact => Chip(padding: padding ?? kDefaultCompactChipPadding, ...)
        .regular => Chip(padding: padding ?? kDefaultRegularChipPadding, ...)
```

**Why.** 3 real wins:

- **Locality.** The default lives on the variant it describes. Adding a new variant requires picking
  a default, the const constructor parameter forces the choice at compile time. Top-level constants
  are easy to add then forget to plumb through.
- **Discoverability.** A user hovering `ChipDensity.compact` in the IDE sees `padding` in the same
  hovercard. Separate `kDefault…` constants are reachable only by name.
- **Build-site uniformity.** Every switch arm references the same expression (`density.padding`).
  No per-arm constant lookup, no chance of pasting the wrong constant into a new arm.

**When to reach for it.** The config is genuinely per-value *and* needed by the package's own code
(build site, default-substitution, etc.). If the "default" is the same across every value, a single
top-level constant suffices. If the config is purely external to the package (callers reach for it
but the package never reads it), a constants module is fine.

**Don't force it.** A discriminator-only enum (`PlatformActionKind`, which each component maps to
its own look) stays plain. Adding empty enum fields for symmetry is ceremony. Nor does a shared enum
carry one platform's config: `PlatformButtonEmphasis` holds nothing Cupertino-only, and
`buildCupertino` picks Cupertino's default disabled colour with one exhaustive `switch` on it, so a
new rank still has to choose one.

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

The deliberate flip side of the
[collection-for rule](#collection-for-collection-if-over-iterablemaptolist) above. That rule is
about *constructing* a data / widget literal, there, `[for (…) …]` reads as data. This rule is about
*transforming, filtering, flattening, or reducing* data, a genuine pipeline, where a stream-style
chain reads as exactly what it is, and re-deriving it with an imperative loop plus a mutable
accumulator obscures the intent (and re-implements a method the SDK already ships).

Prefer the `dart:core` `Iterable` / `Set` / `Map` methods, `where`, `whereType<T>()`, `map`,
`expand`, `Set.difference` / `intersection`, `Map.fromEntries`, `followedBy`, over a `for` loop that
pushes into a growable collection, and over a `[for … if …]` comprehension when the work is
filtering / flattening rather than literal construction:

```dart
// Prefer, set algebra states the intent directly:
final missingFields = baseFields.difference(widgetFields);

// Over, a loop that re-derives `difference` by hand:
final missingFields = <String>{};
for (final field in baseFields) {
  if (!widgetFields.contains(field)) missingFields.add(field);
}
```

```dart
// Prefer, whereType + where + expand + map + toSet:
Set<String> fieldNames(ClassDeclaration node) => node.body.members
    .whereType<FieldDeclaration>()
    .where((member) => !member.isStatic)
    .expand((member) => member.fields.variables)
    .map((variable) => variable.name.lexeme)
    .toSet();
```

When a symmetric check repeats per case (e.g. the Material vs Cupertino build branches), key the
variants in a `Map` and `.entries.expand(…)` over it rather than duplicating the loop body,
data-as-a-map beats copy-pasted control flow. The worked example is
[`test/guards/data_widget_parity.dart`](test/guards/data_widget_parity.dart).

**Boundary:** building a widget `children:` list or any data literal → collection-for (the rule
above). Running a filter / flatten / reduce / set-op pipeline → these methods. A tell: if you seed
an empty collection and mutate it in a loop, that's usually a pipeline wearing a loop's clothes.

**Stay lazy. Materialise deliberately.** Don't end a chain with a reflexive `.toList()`. Leave it an
`Iterable` and let the terminal consumer drive evaluation, `check(…)`, a `for`-in loop,
`Map.fromEntries(…)`, or another pipeline stage all accept an `Iterable` directly. Materialise only
when (a) the result is iterated more than once, a lazy chain re-runs end to end on every pass,
including any I/O such as `parseFile`, or (b) an API genuinely requires a `List`. When you do
materialise a result that won't be mutated, use `.toList(growable: false)` to say so. In the parity
guard `bases` is `.toList(growable: false)` (3 readers, never mutated) while each test's `offenders`
stays a lazy `Iterable` (read once, by `check`).

<a id="dartasync-wait-extensions-over-static-futurewait"></a>

### `dart:async` `wait` extensions over static `Future.wait(...)`

Prefer the `wait` extensions over the static call: the record form `(f1, f2).wait` for a fixed
number of differently-typed futures, `iterable.wait` for a dynamic number of same-typed ones. Both
report failures as `ParallelWaitError`, which carries the per-slot values alongside the per-slot
errors instead of throwing away the successes.

Most of this package is synchronous UI code, so the opportunities are rare.
<a id="listunmodifiable-over-unmodifiablelistview"></a>

### `List.unmodifiable(…)` over `UnmodifiableListView(…)`

Default to `List.unmodifiable(…)`, and the `Set`/`Map` equivalents, for exposing an immutable
collection. It *copies*, so you get a snapshot. The `…View` only *wraps*, so whoever still holds
the original can mutate what the view shows, which is the point when you want a read-through view
of private mutable state and a bug otherwise.

Over data that never changes once built, a view just saves the copy:
`UnmodifiableListView(pages.map((page) => page.items))`. Say at the call site why it can't change.
Not over a filter, which the view walks again on every read, and not where the result is read
several times, since each read runs the mapping again.

<a id="part-part-of-only-when-structurally-needed"></a>

### `part` / `part of` only when structurally needed

Not a smell on its own. Legitimate uses: sealed-class cases across files (Dart 3 requires same
library for sealed subtypes), code-generation outputs (`*.g.dart` from `freezed`,
`json_serializable`, etc.). Avoid for general code organisation, imports/exports are explicit, parts
hide dependencies and leak `_private` symbols across files within the library.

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
  plain value) gets none. Neither does a helper whose callers' suites already cover it, or a widget
  that only passes its settings on, which [a guard](./APPENDIX.md#lost-settings-guard) checks.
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

**Aim for 1 or 2 lines.** A guideline, not a cap: an explanation that earns its length keeps it, and
a decision a reader would otherwise question is worth the sentence. What doesn't earn it is
restating the signature, or rationale that belongs in [`APPENDIX.md`](./APPENDIX.md) behind a
one-line pointer. Surplus lines are noise the next reader pays for and they bury the comment that
mattered, so trim the neighbours whenever you edit a file.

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

When a file needs a symbol *only* for `[Name]` references in dartdoc (not in code), do **not** add a
regular `import`: that pulls the dependency into the runtime import graph and hides intent. Use
Dart's dartdoc-only directive instead:

```dart
/// @docImport '/src/layout/app/platform_app.dart';
library;

import '/src/layout/scaffold/platform_scaffold_data.dart'; // Real code import.
```

**Why.** A regular `import` declares a runtime dependency. If the only reason is
`comment_references` resolution, the runtime graph lies, readers and tooling can't tell the import
is documentation-only, and dead-code elimination has nothing to lean on. `@docImport` keeps
`comment_references` satisfied without polluting the real import set.

**How to apply.** Put the `@docImport` directive(s) as `///` comments directly above the file's
`library;` directive. Code imports stay where they are (regular `import` lines). The `library;`
directive is required for `@docImport` to attach to anything, but `unnecessary_library_directive`
does not fire when a docImport is present.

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
- **`prefer-correct-edge-insets-constructor`**: take the simplest valid constructor, even when
  mirroring an upstream Flutter constant verbatim. Flutter's source uses `.fromSTEB` defensively and
  the rule fires anyway. When you keep the upstream form for traceability, record it in the
  constant's dartdoc next to the simplified value:

  ```dart
  /// Matches upstream `CupertinoSearchTextField.padding`
  /// (`EdgeInsetsDirectional.fromSTEB(5.5, 8, 5.5, 8)`, simplified here since
  /// start == end makes the directional form redundant).
  const kDefaultCupertinoSearchBarPadding = EdgeInsets.symmetric(horizontal: 5.5, vertical: 8);
  ```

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
