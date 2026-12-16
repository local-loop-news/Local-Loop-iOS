# Plan: simulator-only Swift hot reload for agents

Source: @aswincode's post "I cut my iOS edit loop from minutes to about a second". It uses
InjectionLite injected into the app with `DYLD_INSERT_LIBRARIES`, a JSON event log, and a wait
script, so an agent can check a UI edit in about a second instead of doing a full rebuild.

## How this repo differs from the post

| Post assumes | Local Loop | Effect on the plan |
|---|---|---|
| UIKit app (`setNeedsLayout` / `setNeedsDisplay` refresh) | SwiftUI: 35 of 61 files import SwiftUI, 1 imports UIKit | The refresh hook has to be SwiftUI-specific (step 3). This is the biggest change. |
| Large app (55 s rebuilds) | 61 Swift files, plus Firebase and RevenueCat as SPM packages | The win is smaller, but relaunching still loses navigation, sheets and scroll position. |
| Any Xcode | Xcode 27.0, deployment target 26.2, `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` | Pin an InjectionLite release that supports Xcode 27. Check that before anything else (step 0). |
| Existing agent instructions | No `CLAUDE.md`, no `.claude/` | Create `CLAUDE.md` with the reload/rebuild guide (step 6). |
| Parallel worktrees | Claude desktop sessions can run in worktrees | Keep DerivedData and logs inside the worktree, under `build/` (already gitignored). |

## Steps

### 0. Spike (about 30 min, go/no-go)
- Pick the newest InjectionLite tag and confirm it builds and injects with Xcode 27 and the iOS 26 simulator.
- Confirm how InjectionLite finds compiler commands when `-derivedDataPath` and `-resultBundlePath`
  are custom. Also confirm how its watched folders are set (env var such as `INJECTION_DIRECTORIES`, or a default).
- Confirm it handles `ENABLE_DEBUG_DYLIB` (on by default for Debug since Xcode 16: app code lives in `Local Loop.debug.dylib`).
- If any of these fail, stop and decide between InjectionNext and pinning an older Xcode.

### 1. Hot reload build mode: `scripts/hotreload` (new)
- `xcodebuild -project "Local Loop.xcodeproj" -scheme "Local Loop" -configuration Debug -destination 'platform=iOS Simulator,name=…'`
  with `-derivedDataPath build/hotreload/DerivedData` and `-resultBundlePath build/hotreload/Build.xcresult`
  (remove the old result bundle first, or xcodebuild refuses to write it).
- Pass these settings on the command line only: `OTHER_LDFLAGS='$(inherited) -Xlinker -interposable'`,
  `EMIT_FRONTEND_COMMAND_LINES=YES`, `COMPILATION_CACHE_ENABLE_CACHING=NO`.
- Leave `project.pbxproj`, the shared scheme, Debug and Release untouched.

### 2. Injected dylib: `tools/HotReload/` (new Swift package)
- `Package.swift`: depends on InjectionLite pinned to an exact version (`exact:`). Its product is a dynamic library, `HotReloadAgent`.
- The shim starts itself on load and needs no code in the app.
- `scripts/hotreload` builds it for `iphonesimulator` into `build/hotreload/HotReloadAgent.dylib`, then launches the app with:
  `SIMCTL_CHILD_DYLD_INSERT_LIBRARIES=…/HotReloadAgent.dylib SIMCTL_CHILD_HOTRELOAD_LOG=<abs path> SIMCTL_CHILD_HOTRELOAD_ROOT=<worktree root> xcrun simctl launch <udid> com.mitschlagel.Local-Loop`
- The app target never links it, so TestFlight and App Store builds can't contain it.

### 3. App refresh hook, SwiftUI version: `Local Loop/Debug/HotReload.swift` (new)
- An `@Observable` reload counter that listens for InjectionLite's `INJECTION_BUNDLE_NOTIFICATION`
  and increments the counter on the main actor.
- `View.hotReloadable()` modifier. In `#if DEBUG` it reads the counter and erases to `AnyView`, so the
  body runs again after a reload, even if the body's view structure changed. In Release it returns `self`
  and costs nothing.
- Apply it once in each screen and shared component: `Features/*View.swift`, `Components/*.swift`,
  `SupportSheetView`, `SplashView` (about 25 one-line edits). SwiftUI skips a child's body when its inputs haven't changed,
  so a root-only hook would miss component edits.
- `@State`, the `NavigationStack` path and sheets survive a reload. `AppState` lives in `Local_LoopApp`, so it survives too.
- Status pill: an overlay on `AppRootView` (Debug only) showing "Reloaded FeedView.swift · 420 ms" or
  "FeedView.swift didn't compile". It reads the same state the shim reports.

### 4. Machine-readable output and wait script
- The shim writes one JSON line per event to `$HOTRELOAD_LOG` (a host path; simulator apps can write
  to host paths): `{"ts":…, "event":"watching|compiling|reloaded|failed", "file":…, "ms":…, "errors":[…]}`.
  It writes from `DispatchQueue.main.async` so lines stay in order with InjectionLite.
- `scripts/hotreload-wait <file> [--timeout 30]` waits for a `reloaded` or `failed` event for that file
  that is later than the file's mtime:
  - exit 0 when it reloaded
  - exit 1 with `file:line: error` lines when it didn't compile
  - exit 2 on timeout, with a hint (app not running, wrong worktree, or a change that needs a rebuild)

### 5. Warmup and worktree isolation
- After launch, `scripts/hotreload` waits for `watching` in the log, then touches a throwaway file
  under `build/hotreload/` that the watcher covers. That way the save the engine drops after launch is never a real edit.
- Watch only `$HOTRELOAD_ROOT/Local Loop` for the worktree that launched the app.
  Relaunching from another worktree replaces the running app.

### 6. Agent guide: `CLAUDE.md` (new)
- How to run it: `scripts/hotreload` to launch, save the file, `scripts/hotreload-wait <file>`, then a simulator screenshot.
- Reloads right away: SwiftUI `body` changes, modifiers, spacing, `LLColor` / `LLTypography` values, copy, show and hide logic.
- Applies on the next call: view model methods, formatting, computed properties, `FeedStore` / `MarketResolver` logic.
- Needs a revisit: `init`, `.task` / `.onAppear` bodies, stored closures.
- Needs a rebuild: new or removed stored properties (including `@State` / `@Observable` fields), enum cases,
  function signatures, generic types, `Local_LoopApp.init`, asset catalogs, Info.plist, Firebase plists,
  build settings, packages, macros (`@Observable` and `#Preview` count). Final PR verification is always a rebuild.
- Decide between reload and rebuild before saving: "Reloaded" doesn't prove the edit was safe to reload.

### 7. Verify
- Normal Debug and Release builds still succeed, and the Release app binary has no InjectionLite symbols
  (`nm` on the built app).
- End to end: change the padding in `FeedView` and get exit 0 from `hotreload-wait`, then
  break the syntax and get exit 1 with `file:line`.
- Record timings in this file: first save, later saves, and a full rebuild for comparison.

## Upkeep
- InjectionLite tracks Xcode closely and has one maintainer. Keep it pinned and update it with each major Xcode release.
- Xcode's Run button builds won't hot reload, because they don't use the flags. Use `scripts/hotreload` for this workflow.

## Open questions
- Is a Debug-only `.hotReloadable()` on about 25 views acceptable, or should it go only on screens (component edits would then need a revisit or a relaunch)?
- Which simulator should the script use by default (name or UDID)?

## Review (2026-12-16)

Built and verified on Xcode 27.0, iPhone 18 Pro simulator (iOS 27). Setup doc: `docs/hot-reload.md`. Agent guide: `CLAUDE.md`.

- Spike: InjectionLite 3.0.4 (pinned) builds and injects on Xcode 27, including the `.debug.dylib` layout. Its first-save drop is fixed upstream, but the warmup is kept as insurance. It exposes a `Recompiler.onCompilationEvent` hook, which the shim uses. Compiler errors are captured by teeing stdout.
- `-HotReloadingBuildLogsDir <xcactivitylog>` as a launch argument points InjectionLite at the worktree's build log, so it never watches all of `~/Library`.
- SwiftUI hook: `.hotReloadable()` on all 32 view bodies (the 3 `if`/`else` card bodies are wrapped in `Group`). Verified: nested private component edits, model computed properties and `static let` design-system colors all show right away, and scroll position is kept.
- Wait script: exit 0, 1 (file:line errors) and 2 (outside worktree, app dead) all checked.
- Adding `@State` to `SectionHeader` reported "reloaded", then crashed on render, as the post warned. Documented as a rebuild case.
- Timings: normal rebuild + install + relaunch 7 s (27 s on the first incremental build); reloads 0.27–1.16 s, median ~0.55 s; cold build 21 s in both modes.
- Release simulator build succeeds with no InjectionLite symbols. The hot reload Debug app doesn't link the agent. 31/31 unit tests pass.
- Not checked: two worktrees running at once (scoping is by watched folder and per-worktree build log; one app per simulator).
- Seen in passing, not from this change: app log "SWIFT TASK CONTINUATION MISUSE: requestCurrentLocation() leaked its continuation".
