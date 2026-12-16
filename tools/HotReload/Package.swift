// swift-tools-version:5.9
//
// Simulator-only hot reload agent for Local Loop.
//
// Builds InjectionLite plus a small shim into one dynamic library that
// `scripts/hotreload` injects into the app at launch with
// DYLD_INSERT_LIBRARIES. The app target never links this package, so
// TestFlight and App Store builds cannot contain it.

import PackageDescription

let package = Package(
    name: "HotReload",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "HotReloadAgent", type: .dynamic, targets: ["HotReloadAgent"]),
    ],
    dependencies: [
        // Pinned: InjectionLite follows Xcode closely. Bump deliberately
        // with each major Xcode release and re-run the demo checklist.
        .package(url: "https://github.com/johnno1962/InjectionLite", exact: "3.0.4"),
    ],
    targets: [
        // +load entry point. Starts the shim as soon as the dylib is loaded.
        .target(name: "HotReloadAgentBoot"),
        .target(
            name: "HotReloadAgent",
            dependencies: [
                "HotReloadAgentBoot",
                .product(name: "InjectionLite", package: "InjectionLite"),
            ]
        ),
    ]
)
