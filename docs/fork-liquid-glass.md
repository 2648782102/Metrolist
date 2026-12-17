# Fork: native liquid glass on macOS and iOS

This fork adds Apple's native liquid-glass materials to the platform hosts.
The upstream project rejects Liquid Glass UI; see the fork note in
[AGENTS.md](../AGENTS.md#rejected-features).

## Where the glass can go

Every screen in the app is drawn by Compose Multiplatform:

- iOS: `shared/src/iosMain/kotlin/com/metrolist/shared/MainViewController.kt`,
  hosted by `iosApp/iosApp.swift` in a `UIViewControllerRepresentable`.
- macOS: `desktopApp/src/jvmMain/kotlin/com/metrolist/desktop/Main.kt`,
  hosted by an AWT `ComposeWindow`.

SwiftUI's `glassEffect` and AppKit's `NSGlassEffectView` are native views, so
they cannot replace a Compose composable. They can only supply a native layer
around or behind the single Compose canvas. This is the reason the fork's glass
work stays in `iosApp/` and the desktop window host; shared Compose UI is
unchanged. Getting glass inside screens would require either moving those
screens to SwiftUI/AppKit or reproducing the effect in Skia shaders, which is
not the native material.

Both APIs require macOS 26 / iOS 26 or later. The app's deployment targets are
older, so all glass code is gated by `#available` / `@available` and fails
silently on older systems.

## iOS

`iosApp/Glass/LiquidGlassChrome.swift` draws a `GlassEffectContainer` with a
tinted, interactive `glassEffect` dock, overlaid on `AppHostView` in
`iosApp/iosApp.swift`. It is hit-test and accessibility transparent, so the
Compose controller keeps all input. Reduce Motion lowers its opacity.

The file is registered in `iosApp/iosApp.xcodeproj/project.pbxproj`'s app
`Sources` phase. When adding more Swift files to the host, register them the
same way; the CI Swift syntax check uses `-parse` against the iOS simulator SDK.

`iosApp/Configuration/Info.plist` uses an adaptive `LaunchBackground` color set
for the launch screen.

## macOS

`desktopApp/src/jvmMain/swift/MetrolistGlass.swift` is compiled by the
`compileMacLiquidGlass` Gradle task into
`build/mac-glass-library/macos/libmetrolistglass.dylib`, then copied into the
packaged app resources by `syncExternalResources`. It exports two C symbols:

- `metrolist_glass_available` reports whether `NSGlassEffectView` exists.
- `metrolist_install_glass` inserts a `NSGlassEffectView` below the key
  window's content view, clears the window and content backgrounds so the glass
  shows through, and is idempotent.

`MacLiquidGlass.kt` loads the dylib through JNA from
`compose.application.resources.dir`; `Main.kt` calls `installMacLiquidGlass()`
after the first frame. Loading is guarded by `OsUtil.isMac` and the availability
symbol, and failures only log a warning.

`ThemeWindowBackground` still paints the AWT window, content pane and Skia
layer with the theme background. If the glass should be visible through the
whole window rather than only the non-Compose edges, that function and the
`colorScheme.background` surface in `AppContent` must become transparent on
macOS 26+; this is deliberately left as a separate change because it affects
every desktop screen.

## Building and checking

`.github/workflows/fork-checks.yml` validates Swift syntax, the Xcode project,
the Info.plist and the iOS build script on `macos-26`.
`.github/workflows/fork-ios.yml` builds an unsigned IPA with
`./scripts/build_ios.sh --ipa` and uploads it as an artifact.

Local equivalents:

```bash
python3 scripts/test_build_ios.py
plutil -lint iosApp/iosApp.xcodeproj/project.pbxproj
find iosApp -name '*.swift' -print0 | xargs -0 swiftc -parse
xcrun swiftc -emit-library -emit-module -module-name MetrolistGlass \
  -target arm64-apple-macos26.0 -O -o /tmp/libmetrolistglass.dylib \
  desktopApp/src/jvmMain/swift/MetrolistGlass.swift
```

The unsigned IPA still needs Sideloadly or another signing tool, and the macOS
dylib must ship inside the packaged `.app` for the desktop glass to appear.

## Local iOS packaging

The upstream Xcode project declares `sentry-cocoa` 9.33.0 as a Swift Package
dependency whose binary targets download seven `xcframework.zip` archives.
Those downloads are unreliable on this machine, so the fork drops the SPM
dependency and the matching crash-reporting code in `iosApp.swift`. Local crash
logs and manual report sharing remain available.

With that dependency gone, `./scripts/build_ios.sh --ipa` resolves no remote
packages and produces `dist/Metrolist.ipa` directly. The resulting binary still
links the SwiftUI glass APIs and uses `LaunchBackground` for its launch screen.
