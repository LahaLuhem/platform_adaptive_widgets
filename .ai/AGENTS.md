# AGENTS.md, `platform_adaptive_widgets`

For any coding agent. What only Claude Code needs is in [CLAUDE.md](./CLAUDE.md).

A Flutter package on pub.dev. Each `PlatformXxx` widget draws Cupertino on iOS and macOS and
Material everywhere else, so app code never asks which platform it's on. Every release reaches other
people's apps, and pub.dev never unpublishes one.

| Read                                                  | For                                                                                               |
|-------------------------------------------------------|---------------------------------------------------------------------------------------------------|
| [`README.md`](../README.md#why-youd-want-it)          | What the package is for                                                                           |
| [`CODESTYLE.md`](../CODESTYLE.md)                     | Code, tests and prose. Before you write any                                                       |
| [`APPENDIX.md`](../APPENDIX.md)                       | Why things are the way they are                                                                   |
| [`CONTRIBUTING.md`](../CONTRIBUTING.md)               | Branch, commit and PR rules                                                                       |
| [`doc/design_language.md`](../doc/design_language.md) | Which `designLanguage` shapes prune                                                               |
| [`doc/costs.md`](../doc/costs.md)                     | What a pattern costs. Look before you measure, add what you measured                              |
| [`doc/icons/README.md`](../doc/icons/README.md)       | Pairing icons, never by a shared name. Then run the [generator](../tool/README.md#icon-generator) |
| [`example/.ai/AGENTS.md`](../example/.ai/AGENTS.md)   | The demo app                                                                                      |

## Tools

- **`dart analyze --fatal-infos --fatal-warnings .`**, as CI runs it. Read
  [the shared lints](https://github.com/LahaLuhem/dartender/blob/main/lints/lib/analysis_options.yaml)
  before you write code, they're far stricter than Dart's own.
- **`dcm analyze <dir>`** on every folder you touched. `dart analyze` doesn't show its rules, and CI
  doesn't run it.
- **`docker compose -f .github/compose.yaml run --rm lint <tool>`** for `rumdl check .` (Markdown),
  `ryl .` (YAML) and `actionlint`. Never install them by hand.
- **`environment:` in `pubspec.yaml` moves when the code needs a newer Flutter or Dart,** in every
  pubspec at once. `.fvmrc` is the version CI and we use, and Renovate moves it on each release.

## Where things go

- **A folder per widget:** `lib/src/<category>/<widget>/` has the widget, its `*Data` records and
  the types only its API takes. A public type several widgets take sits at the category's root.
- **`internal/` for what the barrel doesn't export,** one per category. A guard checks.
- **Tests and snippets mirror these paths,** ending in `_test.dart` and `_snippet.dart`
  ([why](../APPENDIX.md#src-layout)).
- **`.pubignore` lists what ships.** A new file consumers need goes in it.

## The widget pattern

1. **Extend 1 of the 4 bases** in
   [`platform_widget_base.dart`](../lib/src/foundation/platform_widget_base.dart)
   ([why](../APPENDIX.md#platform-widget-base-hierarchy)).
2. **Override `buildMaterial` and `buildCupertino`,** never `build`. Each needs `@protected` and
   `@visibleForOverriding`, since the analyzer doesn't carry the base's over.
3. **Every field has its place** ([full list](../APPENDIX.md#field-classification)):

   | The field                                                    | Goes on                                                                |
   |--------------------------------------------------------------|------------------------------------------------------------------------|
   | Does something: a callback, a controller, a value, on or off | The widget, flat. Never on a record                                    |
   | A look both platforms have                                   | The widget **and** `_PlatformXxxData`, merged with `??` in both halves |
   | Anything only 1 platform has                                 | `MaterialXxxData` or `CupertinoXxxData`                                |

4. **A field left out sends upstream's own default,** so its type, default and `null` mirror the
   parameter it feeds. A record defaults to its `const` empty one, never `null`
   ([why](../APPENDIX.md#left-out-fields)).

Guards fail the PR on 2, 3 and 4, except a field's type.

## Hard rules

- **The public API is
  [`lib/platform_adaptive_widgets.dart`](../lib/platform_adaptive_widgets.dart).** Anything public
  it doesn't export carries `@internal` ([why](../APPENDIX.md#public-api-via-single-export-file)).
- **Switch on `designLanguage`, never on the platform,** inline and with 1 look per case. Never hand
  both looks to 1 helper, or the unused one ships anyway ([why](../APPENDIX.md#aot-pruning-rules)).
  Don't weaken the guard or the size check behind this.
- **Semver, strictly.** Removing or changing a parameter, a `*Data` field or documented behaviour is
  breaking.
- **Every public symbol has dartdoc,** and a new widget, function or record its row in the README.
- **No `print()`, no `dynamic`.** Logging is the caller's job.
- **The Release run moves `CHANGELOG.md`, `version:`, `example/pubspec.lock` and the tag together.**
  Never edit those by hand, publish, or push a semver tag: a tag publishes, with no way back. When
  told to release: `gh workflow run release.yml -f bump=<bump>`.
- **A `pubspec.lock` is `flutter pub get`'s to write.** Run it in `example/` after changing that
  pubspec.
- **`.idea/` is half tracked on purpose:** the run configurations are shared, the rest is ignored.

## Ask first

Show the options with their costs, mark your pick with `★`, and wait. Small choices count too. A
typo, a lint error or a bug with 1 right fix needs no question.

- **Anything callers see.** Say patch, minor or major before the diff lands. A new dependency
  counts, every app gets it.
- **A new widget, or a change in `lib/src/foundation/`.** Plan it before you write it.
- **A platform changing looks, or a 3rd look** ([why](../APPENDIX.md#android-ios-only)).
- **Overriding a shared lint.** Its reason goes in APPENDIX.
- **Every commit, push and amend,** and any git command that drops work. Show the diff and the
  message first, and stage named paths. Never `--no-verify`.
- **Deleting `.fvm/`, `.dart_tool/` or a lock file.**

## How to work

- **Refactor first when the change needs it.** A special case, a flag through 3 layers or a copied
  block means the shape is wrong. Fix that in a commit of its own that changes no behaviour.
- **M3 and the HIG first,** their accessibility pages included. SDKs and other apps only
  [fill the gaps](../APPENDIX.md#pairing-principles).
- **Try widget changes in the example,** on an Android emulator and an iOS simulator. Run both entry
  points when navigation could change ([why](../APPENDIX.md#two-entry-point-example)).

## Done when

- [ ] `ci / ok` would pass: the `needs:` of the `ok` job in
      [dartender's `ci.yml`](https://github.com/LahaLuhem/dartender/blob/main/.github/workflows/ci.yml),
      with the inputs from [ours](../.github/workflows/ci.yml), and our
      [size check](../.github/workflows/size-regression.yml).
- [ ] `dcm analyze` is clean.
- [ ] `flutter pub publish --dry-run` only warns about uncommitted files, if the change ships.
- [ ] You've said what you didn't check, like "not run on iOS".
