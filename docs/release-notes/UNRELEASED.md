# Unreleased

The build number shown in About and in the settings footer now means something.

`CFBundleVersion` was reset to 1 on every version change, so 1.0.0, 1.0.1 and
1.0.2 all shipped as **build 1** — the field carried no information, nothing
could order two copies of Yatu by it, and a local build was indistinguishable
from the release it was built on. It is now a single monotonic integer that only
ever goes up, which is what the field is for.

## Dev builds through Homebrew

`brew install --cask inquinity/tap/yatu@dev` follows the newest of the latest
release and the latest dev build, so you can try changes before they are
released. It replaces the `yatu` cask rather than sitting beside it; see the
README.

## The supported apps list is Yatu's own, and shorter

Atom, AppCode, Fleet, TextMate and Hyper are no longer supported: each is
discontinued or on life support. If one of them was your chosen app, Yatu will
ask you to pick another the next time you click. Bundle identifiers were
corrected for Sublime Text, VSCodium, Alacritty, CLion, WebStorm, Android Studio
and Zed, so these are now found wherever they are installed and not only in
`/Applications`.

## The toolbar button's folder is more closed

The bar under the folder's tab now reaches the walls, so the button reads as
one shape at toolbar size instead of a floating line.

## Test builds are numbered

Every build, from source or for release, adds one to the build number, which
never goes back. A build made from source also shows the commit it was built
from, so a test build can no longer be mistaken for the release it was built on.

## The app icon follows the system icon style

Yatu's icon is now an Icon Composer icon, so in the Dock, Get Info and Spotlight
it follows System Settings → Appearance → Icon & widget style (Default, Dark,
Clear, Tinted) like other apps. It looks the same in the default style.

## The About box shows the version and build on one line

"Version 1.0.3 build 4" in place of two lines. A test build adds the commit it
was built from, so it cannot be mistaken for a release.
