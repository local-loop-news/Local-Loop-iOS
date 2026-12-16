# Swift hot reload in the simulator

Save a Swift file and see the change in the running simulator in about a second,
on the same screen and with the same state. No rebuild, no relaunch, no tapping back
to where you were. It's built for coding agents: they get a command that reports
whether each save reloaded or didn't compile, so they can check their own UI work fast.

Based on @aswincode's write-up "I cut my iOS edit loop from minutes to about a second",
adapted for this SwiftUI app. The engine is [InjectionLite](https://github.com/johnno1962/InjectionLite)
(MIT, by John Holdsworth).

## Quick start

```bash
scripts/hotreload
```

This builds the app in hot reload mode, boots the **iPhone 18 Pro** simulator, and launches
the app against the local backend (`http://127.0.0.1:3000`). No local server running? Add
`--mock` for built-in mock data. Then edit any Swift file under `Local Loop/`, save, and:

```bash
scripts/hotreload-wait "Local Loop/Features/Feed/FeedView.swift"
```

| Exit | Meaning |
|---|---|
| `0` | `reloaded FeedView.swift in 540 ms`: the new code is running |
| `1` | Didn't compile. Errors print as `file:line:col: error: …`, and the app keeps running the last good code. |
| `2` | No result. A hint says why: the app crashed or isn't running, the file is outside this worktree, it isn't a Swift file, or the save timed out. |

A green pill at the top of the simulator also shows "Reloaded FeedView.swift · 540 ms",
or a red pill with the first compiler error.

Options: `--no-build` (relaunch the last build), `--device "iPhone 17 Pro"` (name or UDID;
default iPhone 18 Pro, or `$HOTRELOAD_DEVICE`), `--mock` (mock backend), `-- <args>` (extra launch arguments).

## Measured on this repo

Xcode 27.0, iPhone 18 Pro simulator (iOS 27), Apple Silicon Mac, December 2026.

| | Time | Keeps screen state |
|---|---|---|
| One-line edit with a normal rebuild + install + relaunch | 7 s (27 s on the first incremental build) | No: back to the top of Feed, splash screen again |
| The same edit with hot reload, first save after launch | ~1.1 s | Yes |
| Later saves (14 measured) | 0.3–1.2 s, median about 0.55 s (bigger files like `FeedView.swift` take longer) | Yes |
| Cold build, normal Debug | 21 s | |
| Cold build, hot reload mode | 21 s | |

Local Loop is small (61 Swift files), so a rebuild is cheap. The bigger win is keeping state:
scroll position, open sheets, the selected tab and navigation all stay put. On a large app,
the post's numbers were 55 s per rebuild against 0.9 s per reload. The post saw hot reload
mode make cold builds about 10% slower, because it can't use Xcode's compilation cache. We didn't
see that here.

## How it works

```
 save FeedView.swift
        │
        ▼
 InjectionLite (inside the app, watching ./Local Loop via FSEvents)
   1. finds FeedView.swift's exact swiftc command in the hot reload build log
   2. recompiles just that file into a small dylib (≈0.3–1 s)
   3. dlopen()s it and repoints the app's call table (-interposable) at the new code
        │
        ├──▶ shim writes {"event":"reloaded","file":"FeedView.swift","ms":540} to build/hotreload/events.jsonl
        │                                   └──▶ scripts/hotreload-wait reads it → exit 0
        └──▶ posts INJECTION_BUNDLE_NOTIFICATION
                 └──▶ HotReload.generation += 1 → every on-screen body runs again (.hotReloadable())
```

**1. Link flag, only for hot reload builds.** `scripts/hotreload` passes these on the
`xcodebuild` command line. The Xcode project, the shared scheme, and normal Debug and Release builds don't change.

| Setting | Why |
|---|---|
| `OTHER_LDFLAGS='$(inherited) -Xlinker -interposable'` | Calls between files go through a table of addresses, so a function can be swapped by changing one entry |
| `EMIT_FRONTEND_COMMAND_LINES=YES` | Writes each file's own `swiftc -primary-file` command into the build log (needed since Xcode 16.3) |
| `COMPILATION_CACHE_ENABLE_CACHING=NO` | Cached builds log `llvmcas://` commands, which can't be replayed |
| `-derivedDataPath build/hotreload/DerivedData` | Keeps each worktree's build and build logs separate |

**2. Engine, injected rather than linked.** `tools/HotReload/` is a small Swift package:
InjectionLite (pinned to an exact version) plus a shim, built into one simulator-only
`HotReloadAgent` dylib. The launcher injects it with
`SIMCTL_CHILD_DYLD_INSERT_LIBRARIES`, so the app binary never contains it, and TestFlight
and App Store builds can't carry a file watcher. (Checked: the Release binary has no InjectionLite
symbols, and the hot reload Debug app doesn't link the agent.)

**3. Shim, for results a machine can read.** InjectionLite only prints prose. The shim
(`tools/HotReload/Sources/HotReloadAgent/HotReloadAgent.swift`) hooks InjectionLite's
compile callback and reload notification, and tees stdout to pick up compiler errors. It writes one JSON line per
event to `build/hotreload/events.jsonl`: `launched`, `watching`, `compiling`, `compiled`,
`reloaded`, `failed` (with `errors`), and `skipped`. It also posts a `HotReloadStatus` notification for the pill.

**4. App hook, for SwiftUI.** The post's app was UIKit, where you mark views for layout and
redraw. SwiftUI needs something else: after a reload, every `body` has to run again with the new code.
`Local Loop/Features/Debug/HotReload.swift` does this:
- An `@Observable` `HotReload.shared.generation` counter goes up on each reload.
- Every view's `body` ends in `.hotReloadable()`. That reads the counter, so SwiftUI tracks it and
  runs the body again on reload. It also erases to `AnyView`, so changing a body's structure
  doesn't change the view's type. It's on every view because SwiftUI skips a child's `body`
  when its inputs haven't changed, so a hook only at the root would miss component edits.
- In Release, `hotReloadable()` returns `self` and does nothing.

**5. Wait command.** `scripts/hotreload-wait` only counts events logged after the file's
last write, so calling it late is fine. It waits half a second for InjectionLite's retry before
reporting, and it notices when the app process has died.

**6. Worktree isolation.** InjectionLite watches only `<worktree>/Local Loop` (set through
`INJECTION_PROJECT_ROOT`). It reads compiler commands from that worktree's build log (passed as
`-HotReloadingBuildLogsDir`), so it never watches all of `~/Library`. Agents in parallel worktrees
don't reload into each other's apps. One catch: there's only one app per simulator, so launching
from another worktree replaces the running app. Give each worktree its own simulator with `--device`.

**7. First-save warmup.** Older InjectionLite releases dropped the first file event after launch.
3.0.4 fixed that (we checked: the first real save reloads). The launcher still spends that first event
on a throwaway file in `build/hotreload/warmup/`, in case a future version brings it back.

## What reloads and what needs a rebuild

Rule of thumb: **if you changed what code *does* and it runs again, it reloads. If you changed
what something *is*, rebuild.**

| Edit | Shows up | Checked here |
|---|---|---|
| `body` content: copy, spacing, modifiers, show/hide logic | Right away | ✅ FeedView copy, ArticleMetaRow separator |
| Anything `body` calls: model computed properties, design-system constants | Right away, because every `body` runs again | ✅ `FeedCategory.title`, `LLColor.textPrimary` |
| Methods that `body` doesn't call: loading, sorting, tap handlers | The next time they run | |
| `init`, `.task`, `.onAppear`, closures stored at setup, `lazy` values | Leave the screen and come back | |
| Stored properties (including new `@State`), enum cases, function signatures | **Rebuild** | ✅ Adding `@State` to `SectionHeader` said "reloaded", then crashed the app on the next render of Settings |
| Generic types, `Local_LoopApp`, asset catalogs, plists, build settings, `Package.swift`, adding or changing macro attributes | **Rebuild** | |

Generics need a rebuild because the compiler specializes them per call site, so there's no single
function to swap. **"Reloaded" doesn't mean the edit was safe to reload**, so decide between reload and
rebuild before you save. If `hotreload-wait` says the app isn't running, relaunch with `scripts/hotreload --no-build`.

## Files

| Path | What it is |
|---|---|
| `scripts/hotreload` | Build, install and launch with injection; warmup; writes `build/hotreload/session.json` |
| `scripts/hotreload-wait` | Waits for a save's result (exit 0, 1 or 2) |
| `tools/HotReload/` | Swift package: InjectionLite 3.0.4 (pinned) plus the shim, built into the injected dylib |
| `Local Loop/Features/Debug/HotReload.swift` | Debug-only SwiftUI refresh hook and status pill |
| `.hotReloadable()` at the end of every `body` | Makes each view run its body again on reload (32 views) |
| `CLAUDE.md` | Agent instructions: when to reload, when to rebuild |
| `build/hotreload/` (gitignored) | DerivedData, build log, `events.jsonl`, `app-stdout.log` |

## Setting it up in another iOS repo

The pieces that carry over directly: `tools/HotReload/`, `scripts/hotreload-wait`, and
`scripts/hotreload` with the project, scheme and bundle ID changed. Then:

1. Add the build flags only on the hot reload command line (table above). Don't put them in the project.
2. For SwiftUI, copy `HotReload.swift` and add `.hotReloadable()` to the end of every `body`. For
   UIKit, on `INJECTION_BUNDLE_NOTIFICATION` walk the windows and visible view controllers and call
   `setNeedsLayout` / `setNeedsDisplay` (plus any render method the screen has).
3. Attach the status pill once at the root view.
4. Add the reload/rebuild guide to the repo's agent instructions.
5. Check it: save a copy change, get exit 0, then break the syntax and get exit 1 with `file:line`.
   Confirm the Release binary has no `InjectionLite` symbols (`nm <app binary> | grep -c InjectionLite`).

## Troubleshooting

| Symptom | Fix |
|---|---|
| `hotreload-wait` exit 2: "no compile command in build log" | New file, or the app was built some other way. Run `scripts/hotreload`. |
| Exit 2: app isn't running | It probably crashed after an unsafe reload (see the rebuild row above). Check `build/hotreload/app-stdout.log`, then run `scripts/hotreload --no-build`. |
| Saves do nothing | The app was relaunched from Xcode's Run button, or from another worktree. Run `scripts/hotreload` again. Run-button builds don't use the flags; that path needs the InjectionNext app instead. |
| "Couldn't load feed" | The local backend at `127.0.0.1:3000` isn't running. Start it, or relaunch with `scripts/hotreload --no-build --mock`. |
| A view doesn't update | Its `body` is missing `.hotReloadable()`. |

## Upkeep

InjectionLite follows Xcode's internals closely and has one maintainer, so it's pinned with
`exact:` in `tools/HotReload/Package.swift`. With each major Xcode release, bump it deliberately
and run the checks in "Setting it up in another iOS repo", step 5. If a release goes bad, hot reload breaks, but the app doesn't:
nothing here ships.
