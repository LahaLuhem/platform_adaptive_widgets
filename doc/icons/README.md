# Pairing icons

A `PlatformIcons` getter is one idea with a Material and a Cupertino drawing. The 2 catalogs name
icons differently, and a shared name can hide 2 drawings, so names never settle a pair. These rules
do: the package's [pairing principles](../../APPENDIX.md#pairing-principles), applied to icons.

The generator writes 2 files next to this one from the [pairs](../../tool/icons/pairs.dart) and
[glyphs](../../tool/icons/glyphs.dart) tables, and
[what they leave out](../../tool/icons/left_out.dart):

| File | One line per |
|---|---|
| [`index.jsonl`](index.jsonl) | Getter: its icons, the looks that mirror it, and every other name that leads to it |
| [`ledger.jsonl`](ledger.jsonl) | Catalog icon: the getters that draw it, why it's left out, or `unpaired` |

<a id="which-icons"></a>

## Which 2 icons pair

Take the first that answers:

1. **The HIG lists the action** in its
   [standard icons](https://developer.apple.com/design/human-interface-guidelines/icons#Standard-icons).
   Cupertino draws that symbol (`trash` for Delete), Material its own icon for the action.
2. **Each platform has an icon that means it.** Pair those, even when they draw different things:
   share is Material's 3 dots, not its `ios_share` copy of Apple's box.
3. **Both draw the same thing, and it means the same.** A heart, for a favourite.
4. **Nothing fits.** [Leave it out](#left-out).

Never borrow the other look's icon, since it ships that look's font. Never use one icon for 2 ideas:
Cupertino's only `bluetooth` pairs with Material's `bluetooth`, and "connected" goes without.

<a id="plain-or-filled"></a>

## Plain or filled

The plain getter is the outline. On Material that's usually the `_outlined` style, but
`star_outlined` and `favorite_outlined` are still solid, so go by the drawing: those outlines are
`star_border` and `favorite_border`.

A `…Fill` twin exists only when both sides have a filled icon of their own, Cupertino's `_fill`
(`_solid` in older names) and Material's default style. So `favoriteFill`, but no `closeFill`.

<a id="right-to-left"></a>

## Right to left

Each entry says which looks mirror its getter in right-to-left, and each look does what its own
platform does. The catalogs' own flags don't decide.

- **Material** follows M3's
  [guidance](https://m3.material.io/foundations/layout/bidirectionality-rtl): directional icons
  like back and forward mirror, clocks and media controls don't. Where it's silent, Android's
  drawable decides (`android:autoMirrored`, in
  [the classic set](https://github.com/google/material-design-icons/tree/master/android) Flutter's
  font is drawn from).
- **Cupertino** flips where SF Symbols does, as SwiftUI draws it under
  `.environment(\.layoutDirection, .rightToLeft)`. Even `scissors`, a right-handed tool the HIG's
  advice for custom icons would leave alone.
- **Where Apple redraws a symbol** for right-to-left instead of flipping it, Cupertino mirrors
  anyway, unless that turns digits, letters or quote marks backwards: `mute` mirrors,
  `numberedList` and `quote` stay put.
- **A getter named for a side never flips,** on either look: left stays left, even where Android's
  drawable mirrors, like `format_align_left`'s.
- **Otherwise Apple's newer, flipping name wins** where a drawing has 2: undo is
  `arrow.uturn.backward` and chat is `bubble`, though CupertinoIcons draws iOS 13's
  `arrow.uturn.left` and `bubble.left`.

Where a catalog's constant disagrees, the getter gets its own `const IconData` with the flag, until
upstream fixes the constant.

<a id="names"></a>

## Names

What it means, not what it draws, in lowerCamelCase: `close`, not `xmark`. [Glyphs](#glyphs) go by
the drawing.

| It's                    | Name it                 | Like                  |
|-------------------------|-------------------------|-----------------------|
| An action the HIG lists | The HIG's word          | `share`, `delete`     |
| Another action          | The verb people say     | `edit`, `refresh`     |
| A thing                 | Its everyday name       | `camera`, `calendar`  |
| A word with 2 meanings  | The one it's paired for | `priceTag`, not `tag` |

One getter per pair. Where the HIG puts 2 actions on a symbol (Cancel and Close on `xmark`), take
the one Material uses, `close`. The rest, and both platforms' own names, go in the
[index](index.jsonl).

<a id="glyphs"></a>

## Glyphs

A `PlatformGlyphs` getter draws the same shape on both looks. `PlatformGlyphs.ellipsisVertical`
draws upright dots everywhere, `PlatformIcons.more` upright on Android and level on iOS.

- **Name it by the shape,** in SF Symbols' words: `ellipsisVertical`, `squareAndArrowUp`, and
  `chevronBackward` for a chevron that flips in right-to-left.
- **It may reuse a `PlatformIcons` getter's icon,** since a shape isn't a second idea, but never
  another glyph's.
- **It adds a shape `PlatformIcons` lacks.** `xmark` would only repeat `close`, so it's refused.

<a id="left-out"></a>

## Left out

An idea missing on one side stays out, and the [ledger](ledger.jsonl) files its icons as
`unpaired`. An icon left out for any other reason, like a drawing another name already covers, goes
in [`left_out.dart`](../../tool/icons/left_out.dart) with why in a few words. Where these rules
don't decide, it's the package's call, and the entry says so. One entry covers every style and name
of an icon.

A catalog release's new icons fail the icons guard, which names them.

<a id="finding-names"></a>

## Finding the names

- **Actions:** Material names the action, Apple the drawing: `delete` and `trash`, `close` and
  `xmark`. CupertinoIcons also keeps some older action names (`delete`, `share`, `add`).
- **Things:** both name the drawing, and a shared name can hide 2.

  | Name      | Material draws  | Cupertino draws |
  |-----------|-----------------|-----------------|
  | `tag`     | a hashtag       | a price tag     |
  | `pin`     | a PIN code      | a push pin      |
  | `power`   | a plug          | a power button  |
  | `forward` | a solid arrow   | a chevron       |
  | `camera`  | a lens aperture | a camera        |

- **SF Symbols:** the HIG spells today's names, CupertinoIcons the iOS 13 ones.

  | HIG                    | CupertinoIcons     |
  |------------------------|--------------------|
  | `square.and.arrow.up`  | `square_arrow_up`  |
  | `magnifyingglass`      | `search`           |
  | `document.on.document` | `doc_on_doc`       |
  | `arrow.uturn.backward` | `arrow_uturn_left` |

- **Meanings:** Google's [icon browser](https://fonts.google.com/icons?icon.set=Material+Icons)
  searches each Material icon's tags, so "hashtag" finds `tag`.
- **What Apple uses a symbol for:** where the HIG doesn't say, its own apps do. Their code names the
  symbols, and the strings around one tell its job. In Music, `quote.bubble` sits by the queue
  button's `list.bullet`, so it's the lyrics button:

  ```bash
  strings -a /System/Applications/Music.app/Contents/MacOS/Music | grep -Fx -C3 quote.bubble
  ```

  Safari and other iOS apps are in Xcode's simulator runtimes, under
  `/Library/Developer/CoreSimulator/Volumes`.
