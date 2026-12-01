//
//  Model.swift
//  YatuUpstream
//
//  Provenance: this is the dependency-free half of upstream's
//  OpenInTerminalCore/App.swift (Jianing Wang, 2020, MIT) — the `AppType`
//  declaration, copied verbatim apart from this header. Upstream's `App`
//  struct came with it until 2026-11-30, when nothing used it and it was removed.
//
//  It is NOT a copy made for convenience. YatuKit's `SupportedApps` and `Role`
//  refer to `AppType` by name, so the type must exist in a module they can
//  import. Upstream's own App.swift cannot supply it:
//  its `Openable` extension reaches FinderManager, DefaultsManager,
//  ScriptManager, Constants, OITError and logw — that is, the whole of
//  OpenInTerminalCore, including the three pieces Yatu exists to replace
//  (findings L1, L2 and L3 in docs/DESIGN.md §3).
//
//  Keep this file in step with upstream's declarations on sync. It deliberately
//  carries no behaviour; launching lives in YatuKit.
//

import Foundation

public enum AppType: String, Codable {
    case terminal
    case editor
}
