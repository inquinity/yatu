# Dead-code notes

Why findings are accepted in `docs/dead-code-baseline.txt` (written by `scripts/outskirts.sh --write-baseline`, never
edited by hand). Dated, newest first. A new finding fails `just dead-code`.

## 2026-11-30: first outskirts scan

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
