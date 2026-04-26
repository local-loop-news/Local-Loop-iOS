//
//  ContentView.swift
//  Local Loop
//
//  Created by Spencer Jones on 4/14/26.
//

import SwiftUI

struct ContentView: View {
    @Environment(LLAppState.self) private var appState
    @State private var isShowingSplash = true

    var body: some View {
        ZStack {
            AppRootView()

            if isShowingSplash {
                SplashView()
                    .transition(.opacity)
            }
        }
        .task {
            await bootstrapApp()
        }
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
