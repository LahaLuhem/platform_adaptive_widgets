# Tools

Scripts that generate code and docs, and check what release builds keep. Run them from the repo
root. None of them ship with the package.

| Tool                                      | What it does                                                    | When to run it                                    |
|-------------------------------------------|-----------------------------------------------------------------|---------------------------------------------------|
| [Icon generator](#icon-generator)         | Writes the icon getters and their data from the table           | After editing a file in `icons/`                  |
| [Size check](#size-check)                 | Fails when a release build keeps the look it doesn't draw       | CI runs it on every PR, or try it before you push |
| [Size report differ](#size-report-differ) | Lists what grew or shrank between 2 builds                      | When measuring what a change costs                |

## Icon generator

```bash
dart run tool/generate_icons.dart
```

Pair icons in [`icons/pairs.dart`](./icons/pairs.dart) by
[the pairing rules](../doc/icons/README.md), then run the generator. An icon with no counterpart
needs nothing, and [`icons/left_out.dart`](./icons/left_out.dart) takes one left out for another
reason, with why.

The generator checks every entry against material_ui's and cupertino_ui's icon catalogs first, so a
typo or a missing right-to-left call stops it before it writes anything. Then it rewrites every file
that starts with `// Generated from tool/icons/pairs.dart`, and the JSONL files in
[`doc/icons/`](../doc/icons/), which can't carry that comment.

Don't edit those files by hand. The icons guard in `test/guards/` fails CI when one doesn't match
the table, so a hand edit or a forgotten run can't land. After a catalog release, it names the new
icons.

## Size check

Release builds should keep only the look their platform draws
([why it matters](../README.md#compile-time-platform-pruning-verified)).
[`size_harness/`](./size_harness/lib/main.dart) is a small app that uses every way the package picks
a look. The check reads its release build and fails if the other look's code goes over budget, or if
a single one of the other look's icons made it in.

```bash
cd tool/size_harness
flutter create --platforms=android .
flutter build apk --release --analyze-size --target-platform=android-arm64
cd ../..
dart tool/check_size_regression.dart
```

For iOS, swap in `flutter create --platforms=ios .` and
`flutter build ios --release --no-codesign --analyze-size`. The shared IntelliJ run config does the
Android run in one click.

<details>
<summary>What each step is for</summary>

- `flutter create` makes the platform folders, which the harness keeps out of git.
- `--analyze-size` writes a size report to `~/.flutter-devtools`. The check reads the newest one,
  or the one you pass it, along with the icons the build kept.

</details>

CI runs both platforms on every PR
([`size-regression.yml`](../.github/workflows/size-regression.yml)). When it fails, it lists the
biggest offenders. Fix the leak. A budget goes up only when an SDK update grows what every build
keeps, never to quiet a leak ([the rules](../APPENDIX.md#aot-pruning-rules)).

## Size report differ

```bash
dart tool/diff_size_reports.dart <before.json> <after.json> [filter]
```

Lists what moved between 2 `--analyze-size` reports, biggest first. Build the harness as it is and
with your change to get the 2 reports. The filter keeps only paths that mention it: `cupertino` on
Android or `material` on iOS counts just the look the platform doesn't draw.

What you measure goes in [`doc/costs.md`](../doc/costs.md).
