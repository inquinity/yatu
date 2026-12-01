//
//  Version.swift
//  YatuKit
//
//  Version values come from the bundle at runtime, and from Version.xcconfig at
//  build time (scripts/ver and scripts/build-id read it, scripts/build.sh stamps it). A binary run outside a
//  bundle — a unit test, or the executable straight out of .build — reports
//  "0.0.0-dev" rather than guessing.
//

import Foundation

public enum Version {

    /// CFBundleShortVersionString, e.g. "1.0.0".
    public static let short: String =
        bundleValue("CFBundleShortVersionString") ?? "0.0.0-dev"

    /// CFBundleVersion: the build number, a whole number ("4") from the odometer in scripts/build-id.
    public static let build: String =
        bundleValue("CFBundleVersion") ?? "0"

    /// The commit scripts/build.sh stamped into the bundle, when there is one.
    public static var buildCommit: String? { bundleValue("YatuBuildCommit") }

    /// "release" for the build the release procedure makes, "dev" for any other (scripts/build.sh stamps it).
    public static var buildKind: String? { bundleValue("YatuBuildKind") }

    /// "1.0.2 build 4" for a release; any other build adds the commit: "1.0.3 build 5 · 1a2b3c4+".
    public static var display: String {
        let release = "\(short) build \(build)"
        guard buildKind != "release", let commit = buildCommit else { return release }
        return "\(release) · \(commit)"
    }

    /// The OpenInTerminal-Lite version this build is based on.
    public static var upstreamVersion: String? { bundleValue("YatuUpstreamVersion") }

    private static func bundleValue(_ key: String) -> String? {
        guard let value = Bundle.main.object(forInfoDictionaryKey: key) as? String,
              !value.isEmpty else { return nil }
        return value
    }
}
