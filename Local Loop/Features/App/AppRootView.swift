import SwiftUI

struct AppRootView: View {
    @AppStorage(SettingsKeys.textSize) private var textSizeRawValue = TextSizeOption.medium.rawValue
    @AppStorage(SettingsKeys.appearance) private var appearanceRawValue = AppearanceOption.system.rawValue
#if DEBUG
    @AppStorage(SettingsKeys.debugEnvironment) private var debugEnvironmentRawValue = DebugEnvironmentOption.local.rawValue
    @State private var isShowingDebugMenu = false
#endif
    @State private var selectedTab: AppTab = .feed

    var body: some View {
        TabView(selection: $selectedTab) {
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
