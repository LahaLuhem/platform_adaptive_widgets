# AGENTS.md, `example/`

The demo app. [The package's own guide](../../.ai/AGENTS.md) applies here too, and
[`CODESTYLE.md`](../CODESTYLE.md) has the app's style.

- **It isn't a package,** so there's no semver, and any dependency will do.
- **2 entry points, 1 set of demos** ([why](../../APPENDIX.md#two-entry-point-example)). Pick one
  with `flutter run -t`:
  - [`lib/main.dart`](../lib/main.dart): `PlatformTabScaffold` owns the tabs.
  - [`lib/main_go_router.dart`](../lib/main_go_router.dart): go_router owns them.
- **Every feature has the same shape,** under `lib/features/<feature>/`:

  | Folder     | Holds                                                                          |
  |------------|--------------------------------------------------------------------------------|
  | `views/`   | `<feature>_view.dart` and its `_view_model.dart`, then a folder per sub-screen |
  | `widgets/` | What only this feature uses                                                    |
  | `data/`    | Its models, enums and the like, a folder per kind                              |

- **Nothing of its own to observe, no view model,** like `about/`.
- **`core/` is for what several features use.** Used by 1, it belongs to that one.
