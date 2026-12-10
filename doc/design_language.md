# Working with `designLanguage`

Release builds keep only the look they show, as long as the compiler can tell which arm is dead. A
`switch (designLanguage)` with one look per case always lets it, at a call site or inside a getter.
So does `isMaterial` or `isCupertino`, read right in an `if`.

| You're picking                          | Write                                             |
|-----------------------------------------|---------------------------------------------------|
| A widget or value at one call site      | [The switch](#one-call-site), right there         |
| Something only one look gets            | [`if (isCupertino)`](#one-look), right there      |
| A widget you reuse                      | A [`PlatformWidgetBase`](#reused-widget) subclass |
| A value you use in many places          | A [static getter](#use-as-is) with the switch     |
| A value you branch on, to pick a widget | That getter [plus a pragma](#branch-on)           |

<a id="one-call-site"></a>

## At one call site

```dart
switch (designLanguage) {
  .material => CalendarDatePicker(...),
  .cupertino => CupertinoDatePicker(...),
}
```

For a one-off, it replaces `PlatformWidget`. Wrap it in a `Builder` when the arms need their own
`BuildContext`, and put a child both arms share in a local variable.

<a id="one-look"></a>

## Something only one look gets

```dart
children: [
  ...,
  if (isCupertino) const CupertinoListTileChevron(),
]
```

`isMaterial` and `isCupertino` carry `designLanguage`'s pragma, so the other look's release build
drops the branch, `!` and `&&` included ([measured](./costs.md#one-look-getters)). To pick between
both looks, keep the switch: a new look can't slip past it.

<a id="reused-widget"></a>

## A widget you reuse

```dart
class AppDatePicker extends PlatformWidgetBase {
  const AppDatePicker({super.key});

  @override
  Widget buildMaterial(MaterialBuildContext context) => CalendarDatePicker(...);

  @override
  Widget buildCupertino(CupertinoBuildContext context) => CupertinoDatePicker(...);
}
```

Release builds keep only the half they show ([measured](./costs.md#base-dispatch)), and only the
base can call either half, since only it can make their contexts. Keep those context types in your
overrides: a half that takes a plain `BuildContext` can be called from anywhere.

Both getters below switch the same way. What differs is what the caller does with the answer.

<a id="use-as-is"></a>

## A value you use as is

```dart
abstract final class ConstSizes {
  static BorderRadius get curvature => switch (designLanguage) {
    .material => const .all(.circular(12)),
    .cupertino => const .all(.circular(10)),
  };
}

final decoration = BoxDecoration(borderRadius: ConstSizes.curvature);
```

Release builds swap each read for the constant, the same code as writing the switch at each call
site ([measured](./costs.md#value-getter)).

A getter can hand back a widget too, with a `const` one per arm, like `const Icon(Icons.add)`. Every
read is then the same instance, so a parent's rebuild skips it, as it would a `const` at the call
site ([measured](./costs.md#icon-per-look)).

<a id="branch-on"></a>

## A value you branch on

```dart
abstract final class Shapes {
  @pragma('vm:platform-const-if', !kDebugMode)
  static CardShape get card {
    switch (designLanguage) {
      case .material:
        return .round;
      case .cupertino:
        return .squircle;
    }
  }
}

Widget build(BuildContext context) => switch (Shapes.card) {
  .round => const RoundCard(),
  .squircle => const SquircleCard(),
};
```

To drop `SquircleCard` from Android, the compiler has to know the answer at that second switch.
Without the pragma it only does when it inlines the getter (pastes its body in), which it doesn't
promise. The pragma swaps every read for the constant first, so it always knows
([measured](./costs.md#getter-picking-code)).

- **A switch statement, not an expression.** The expression passes in debug and tests, then fails
  the release build with "cannot evaluate to a constant". A conditional builds, but a new look would
  land on its `else` side without a compile error.
- **Keep `!kDebugMode`**, so debug builds follow `debugDefaultTargetPlatformOverride` like
  `designLanguage` does.

<a id="avoid"></a>

## Avoid

| Shape                                                                  | What goes wrong                                                                                                                            |
|------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------|
| A `_` arm, `when`, `\|\|`, `==` or `if-case` on `designLanguage`       | Doesn't fold, so what the other arm builds stays ([why](../APPENDIX.md#aot-pruning-rules)). For an `if`, use `isMaterial` or `isCupertino` |
| `isMaterial` copied into a local first                                 | Some of the other look stays ([cost](./costs.md#one-look-getters))                                                                         |
| A getter on the value, like an extension's `designLanguage.isMaterial` | Doesn't fold, so the other look stays whole ([cost](./costs.md#one-look-getters))                                                          |
| A helper handed both looks, like `platformValue` or `PlatformWidget`   | The other look stays ([why](../APPENDIX.md#aot-pruning-rules), [cost](./costs.md#both-looks-in-one-call))                                  |
| `static final`, pragma or not                                          | Debug keeps the first value, so tests can't flip the platform. Without the pragma, every read also checks it's set                         |

A getter is never `const`, since `designLanguage` isn't a constant expression. A call site that was
all `const` allocates on every build once it reads one, so keep the switch there, with a `const` arm
per look.
