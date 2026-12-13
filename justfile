# Project tasks. The work stays in scripts/ -- these recipes are the one place those scripts are
# named and strung together (see docs/RELEASING.md).
#
# Requires `just` (brew install just). Every recipe also works by calling the underlying scripts/
# script directly.

set shell := ["bash", "-eu", "-o", "pipefail", "-c"]

name := "Yatu"

# List the available tasks.
default:
    @just --list

# Build Yatu.app into dist/, counted on the build-number odometer and stamped with the commit.
build *args:
    scripts/build.sh {{ args }}

# Run the unit tests, then the shell tests. SwiftPM's output goes to build.noindex/.
test *args:
    swift test --scratch-path build.noindex {{ args }}
    scripts/test-scripts.sh

# shellcheck every script, and check the shared files are current.
lint:
    shellcheck scripts/*.sh scripts/ver scripts/build-num scripts/build-id scripts/conventions-check scripts/local-secret
    scripts/conventions-check

# Unused-code scan with outskirts (brew install tiny-earth-moon/tap/outskirts); new findings fail. See docs/dead-code-notes.md.
dead-code:
    scripts/outskirts.sh

# Print "<version> build <build number>".
version:
    @printf '%s build %s\n' "$(scripts/ver)" "$(scripts/build-num)"

# Remove build output; keeps dist/ and the files of a release in progress.
clean:
    rm -rf build.noindex

# Preview the release notes `just release` would compose.
notes:
    scripts/compose-release-notes.sh --version "$(scripts/ver)" --name "{{ name }}"

# Raise the target version above the latest release (minor|major). Never lowers it.
bump segment:
    scripts/bump-version.sh {{ segment }}

# Prepare a release: next build number, composed notes, commit "Release <v> build <n>", signed tag v<v>. --dev: only the signed tag dev-<v>-<n>. Builds and pushes nothing.
release *args: _require-clean _require-notes
    #!/usr/bin/env bash
    set -euo pipefail
    dev=false
    for arg in {{ args }}; do
        case "$arg" in
            --dev) dev=true ;;
            *) echo "unknown argument: $arg (the only one is --dev)" >&2; exit 2 ;;
        esac
    done
    v="$(scripts/ver)"
    latest="$(git tag -l 'v[0-9]*.[0-9]*.[0-9]*' | sed 's/^v//' | sort -V | tail -n 1)"
    if [[ -n "$latest" ]]; then
        top="$(printf '%s\n%s\n' "$latest" "$v" | sort -V | tail -n 1)"
        if [[ "$latest" == "$v" || "$top" != "$v" ]]; then
            echo "target $v is not above the latest release v$latest: raise it with just bump <minor|major>" >&2; exit 1
        fi
    fi
    if [[ "$dev" == true ]]; then
        # A dev build changes nothing in the tree: the tag alone records its version and build number.
        existing="$(git tag --points-at HEAD --list "dev-$v-*")"
        if [[ -n "$existing" ]]; then
            echo "HEAD already carries the dev tag $existing: publish that, or commit something new" >&2; exit 1
        fi
        n="$(scripts/build-id --bump --number)"
        git tag -s "dev-$v-$n" -m "{{ name }} $v build $n (dev build)"
        printf '\nTagged dev-%s-%s (signed). Next: just publish check --dev, build, notarize, verify; then push, draft, publish, cask with --dev --go\n\n' "$v" "$n"
        scripts/release.sh check --dev
        exit 0
    fi
    n="$(scripts/bump-version.sh build)"
    notes="docs/release-notes/$v.md"
    scripts/compose-release-notes.sh --version "$v" --name "{{ name }}" > "$notes.tmp"
    mv "$notes.tmp" "$notes"
    scripts/compose-release-notes.sh --stub > docs/release-notes/UNRELEASED.md
    git add Version.xcconfig "$notes" docs/release-notes/UNRELEASED.md
    git commit -m "Release $v build $n"
    git tag -s "v$v" -m "{{ name }} $v"
    printf '\nTagged v%s (signed). Next: just publish check, build, notarize, verify; then push, draft, publish, cask with --go\n\n' "$v"
    scripts/release.sh check

# Run one release stage for the version in Version.xcconfig (see scripts/release.sh --help).
publish stage="check" *args:
    scripts/release.sh {{ stage }} {{ args }}

# Regenerate the Icon Composer document the app icon is built from.
icon:
    scripts/make-icon.swift --composer=Resources/AppIcon.icon

# Re-render the icon concept board for review. Changes nothing the app uses.
icon-concepts:
    docs/icon-concepts/make-concepts.swift docs/icon-concepts

# Report what is installed, whether the Finder extension is enabled, and what brew thinks.
which:
    scripts/which-yatu.sh

# Fire hostile input at an INSTALLED Yatu. Scratch only; prefs restored. See --help.
attack-matrix *args:
    scripts/attack-matrix.sh {{ args }}

# (internal) fail before anything changes if the notes cannot be composed
_require-notes:
    @scripts/compose-release-notes.sh --check

# (internal) fail unless the working tree is clean
_require-clean:
    @[[ -z "$(git status --porcelain --untracked-files=no)" ]] || { echo "working tree is dirty: commit or stash first" >&2; exit 1; }
