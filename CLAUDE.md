# Local Loop iOS

SwiftUI app (iOS 26.2+, Xcode 27). Sources in `Local Loop/`, unit tests in `Local LoopTests/`.
Firebase and RevenueCat come in through Swift Package Manager.

## Verifying UI changes: use hot reload

For UI work, check your edits in the simulator with hot reload instead of rebuilding.
A save usually shows up in about a second, on the same screen and with the same state.
Setup and internals: [docs/hot-reload.md](docs/hot-reload.md).

```bash
scripts/hotreload                 # build + launch on iPhone 18 Pro (once per session)
# edit and save a Swift file in Local Loop/, then:
scripts/hotreload-wait "Local Loop/Features/Feed/FeedView.swift"
# then take a simulator screenshot to check the result
```

The app talks to the local backend at `http://127.0.0.1:3000`. If it isn't running
("Couldn't load feed"), add `--mock` to use built-in mock data.

`scripts/hotreload-wait` exit codes:
- `0`: reloaded. The new code is running.
- `1`: didn't compile. It prints `file:line: error:`. Fix and save again. The app keeps the last good code.
- `2`: no result. Read the hint. Usually the app isn't running (relaunch with `scripts/hotreload --no-build`), or the change needs a rebuild.

### Decide reload or rebuild before you save

"Reloaded" doesn't mean the edit was safe to reload. If you change what a type *is*, the
wait script still says reloaded, and then the app shows stale state or crashes.
Rule of thumb: if you changed what code *does* and it runs again, it reloads. If you
changed what something *is*, rebuild with `scripts/hotreload`.

| Kind of edit | How it shows up |
|---|---|
| SwiftUI `body` content, modifiers, spacing, colors, fonts, copy, show/hide logic; anything `body` calls, such as computed properties on models (`FeedCategory.title`) and `LLColor` / `LLTypography` constants | Right away (every `body` runs again after a reload) |
| View model / store methods that `body` doesn't call: loading, sorting, formatting, tap handlers | The next time the code runs (tap again, pull to refresh) |
| `init`, `.task` / `.onAppear` bodies, closures stored at setup, `lazy` or cached values | Leave the screen and come back |
| Stored properties (including new `@State`, `@AppStorage`, `@Observable` fields), enum cases, function signatures, generic types (for example `SettingsSegmentedRow<Content>`), `Local_LoopApp`, asset catalogs (including the named colors behind `LLColor`), `Info.plist`, Firebase plists, build settings, packages, adding or changing macro attributes (`@Observable`, `#Preview`) | Rebuild |

### Rules for views
- Every `body` ends with `.hotReloadable()` (see `Local Loop/Features/Debug/HotReload.swift`).
  Add it to new views. It does nothing in Release.
- Bodies that start with `if`/`switch`: wrap them in `Group { … }.hotReloadable()`.

### Final verification is a real build
Before you commit or open a PR, do a normal build (and run tests when logic changed). Hot reload only covers the edit loop.

```bash
xcodebuild -project "Local Loop.xcodeproj" -scheme "Local Loop" -destination 'platform=iOS Simulator,name=iPhone 18 Pro' build
```

## Conventions
- Task plans and review notes live in `tasks/`.
- Version bumps: `scripts/bump <major|minor|patch>`.
