# Dead-code notes

Why findings are accepted in `docs/dead-code-baseline.txt` (written by `scripts/outskirts.sh --write-baseline`, never
edited by hand). Dated, newest first. A new finding fails `just dead-code`.

## 2026-11-30: first scan reviewed; baseline emptied

Every one of the 37 findings from the first scan was reviewed and the baseline is now empty. Nothing is accepted
as known; a new finding fails `just dead-code` from a clean start.

- **Removed as dead:** `Brand.violet` (the SwiftUI wrapper; `AboutView` uses `violetResolved`),
  `SupportedApps.shortName`, `SupportedApps.isSupported(_:)`, `SupportedApps.is(_:is:)` and `SupportedApps.app`
  (upstream leftovers with no caller), `Version.upstreamVersion`, `LaunchError.launchFailed` (never thrown),
  the `role` parameter of `MenuModel.items` (the menu is the same for both roles), and the `App` struct and its
  `Equatable` extension in `YatuUpstream/Model.swift` (only the removed code used it; `AppType` stays). The
  `YatuUpstream` imports that nothing used were dropped from seven files. None of these is reached through a
  bundle key, the Objective-C runtime or the Finder extension's entry points. The `YatuUpstreamVersion` key is still
  stamped into `Info.plist` by `scripts/build.sh`; that is a build artefact, not code, and is left alone.
- **Redundant public accessibility:** YatuKit is a library target that only the package's own targets use, so
  `public` on `Brand`, `FinderTarget`, `FinderScriptingQuery`, `LaunchError`, `RequestHandler`, `Version` and their
  members was dropped. Narrowing them exposed the same finding on `FinderQuerying`, `Settings` and `PreferenceStore`
  (their only public use was through those types), which were narrowed too. The tests reach all of it with
  `@testable`.
- **False positive, ignored in source:** `LaunchCoordinator.retained` is assign-only on purpose, because
  `NSApplication` holds its delegate weakly and this is the strong reference. It carries an `outskirts:ignore`
  comment with that reason. Deleting it would let the coordinator be released while the app runs.

## 2026-11-30: first outskirts scan (as found)

The first scan reported 37 findings, all baselined as known so the gate can start strict. They have **not** been
reviewed one by one; this is the list to work down, removing an entry from the baseline (`--prune-baseline`) as each
is fixed:

- **Redundant public accessibility** (`Brand`, `FinderTarget`, `Launcher.LaunchError`, `RequestHandler`, `Version`):
  YatuKit is a library target, and these are only used inside it. Making them internal is safe, but a unit test may
  rely on `@testable`, so check `swift test` after each.
- **Unused imported module `YatuUpstream`** in six files: probably left over from the fork; remove the imports.
- **Possibly dead code**: `Brand.violet`, `SupportedApps.shortName`, `SupportedApps.isSupported(_:)`,
  `SupportedApps.is(_:is:)`, an unused `app` property, `Version.upstreamVersion`, `LaunchError.launchFailed`,
  the `role` parameter of `MenuModel`, the assign-only `Yatu.retained`, and the `YatuUpstream` `App` struct and
  extension. Confirm each is not used through the Finder extension or a bundle key before deleting.
