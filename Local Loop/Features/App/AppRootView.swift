import SwiftUI

struct AppRootView: View {
    @Environment(LLAppState.self) private var appState
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(SettingsKeys.textSize) private var textSizeRawValue = TextSizeOption.medium.rawValue
    @AppStorage(SettingsKeys.appearance) private var appearanceRawValue = AppearanceOption.system.rawValue
#if DEBUG
    @AppStorage(SettingsKeys.debugEnvironment) private var debugEnvironmentRawValue = DebugEnvironmentOption.local.rawValue
    @State private var isShowingDebugMenu = false
#endif
    private let analytics: any AnalyticsClient

    init(analytics: (any AnalyticsClient)? = nil) {
        self.analytics = analytics ?? LLAnalyticsFactory.makeDefault()
    }

    var body: some View {
        TabView(selection: selectedTabBinding) {
            Tab(AppTab.feed.title, systemImage: AppTab.feed.icon, value: AppTab.feed) {
                NavigationStack {
                    FeedView()
                }
            }

            Tab(AppTab.sources.title, systemImage: AppTab.sources.icon, value: AppTab.sources) {
                NavigationStack {
                    SourcesView()
                }
            }

            Tab(AppTab.live.title, systemImage: AppTab.live.icon, value: AppTab.live) {
                NavigationStack {
                    LivePlaceholderView()
                }
            }

            Tab(AppTab.settings.title, systemImage: AppTab.settings.icon, value: AppTab.settings) {
                NavigationStack {
                    SettingsView()
                }
            }
        }
        .dynamicTypeSize(selectedDynamicTypeSize)
        .preferredColorScheme(selectedColorScheme)
        .onAppear {
            analytics.track(.tabSelected(tab: appState.navigation.selectedTab.analyticsName))
        }
        .onChange(of: appState.navigation.selectedTab) {
            analytics.track(.tabSelected(tab: appState.navigation.selectedTab.analyticsName))
        }
        .onChange(of: scenePhase) {
            if scenePhase == .active {
                Task {
                    await appState.market.refreshFromLocationIfNeeded()
                    await appState.weatherAlerts.refresh(
                        marketID: appState.market.currentMarket.id,
                        trigger: .appForegroundResume
                    )
                }
            }
        }
#if DEBUG
        .id(debugEnvironmentRawValue)
        .sheet(isPresented: $isShowingDebugMenu) {
            DebugMenuView()
                .presentationDetents([.medium])
        }
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 1.0)
                .onEnded { _ in
                    isShowingDebugMenu = true
                }
        )
#endif
    }

    private var selectedDynamicTypeSize: DynamicTypeSize {
        (TextSizeOption(rawValue: textSizeRawValue) ?? .medium).dynamicTypeSize
    }

    private var selectedColorScheme: ColorScheme? {
        (AppearanceOption(rawValue: appearanceRawValue) ?? .system).colorScheme
    }
}

#Preview {
    AppRootView()
}

extension AppRootView {
    private var selectedTabBinding: Binding<AppTab> {
        Binding(
            get: { appState.navigation.selectedTab },
            set: { newValue in
                appState.navigation.selectedTab = newValue
            }
        )
    }
}
