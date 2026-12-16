//
//  ContentView.swift
//  Local Loop
//
//  Created by Spencer Jones on 4/14/26.
//

import SwiftUI

struct ContentView: View {
    @Environment(AppState.self) private var appState
    @State private var isShowingSplash = true
    @AppStorage(SettingsKeys.hasCompletedOnboarding) private var hasCompletedOnboarding = false

    var body: some View {
        ZStack {
            if hasCompletedOnboarding {
                AppRootView()
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: .bottom).combined(with: .opacity),
                            removal: .opacity
                        )
                    )
                    .zIndex(1)
            } else {
                OnboardingView()
                    .transition(
                        .asymmetric(
                            insertion: .identity,
                            removal: .opacity
                        )
                    )
                    .zIndex(0)
            }

            if isShowingSplash {
                SplashView()
                    .transition(.opacity)
            }
        }
        .toastOverlay(appState.toast)
        .hotReloadStatusPill()
        .animation(.easeInOut(duration: 0.35), value: hasCompletedOnboarding)
        .task {
            appState.support.startObservingCustomerInfoUpdatesIfNeeded()
            await bootstrapApp()
        }
        .hotReloadable()
    }

    private func bootstrapApp() async {
        async let minimumDelay: Void = ensureMinimumSplashTime()
        async let initialLoad: Void = performInitialLoad()

        _ = await (minimumDelay, initialLoad)

        await MainActor.run {
            withAnimation(.easeOut(duration: 0.25)) {
                isShowingSplash = false
            }
        }
    }

    private func performInitialLoad() async {
        let backendService = LLBackendServiceFactory.makeDefault()
        await appState.market.refreshFromLocationIfNeeded()

        _ = try? await backendService.fetchSources(market: appState.market.currentMarket.id)
    }

    private func ensureMinimumSplashTime() async {
        try? await Task.sleep(for: .milliseconds(800))
    }
}

#Preview {
    ContentView()
        .withPreviewAppState()
}
