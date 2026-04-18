import SwiftUI

struct AppRootView: View {
    @AppStorage(SettingsKeys.textSize) private var textSizeRawValue = TextSizeOption.medium.rawValue
    @AppStorage(SettingsKeys.appearance) private var appearanceRawValue = AppearanceOption.system.rawValue
    @State private var selectedTab: AppTab = .feed

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab(AppTab.feed.title, systemImage: AppTab.feed.systemImageName, value: AppTab.feed) {
                NavigationStack {
                    FeedView()
                }
            }

            Tab(AppTab.sources.title, systemImage: AppTab.sources.systemImageName, value: AppTab.sources) {
                NavigationStack {
                    SourcesView()
                }
            }
        }
        .dynamicTypeSize(selectedDynamicTypeSize)
        .preferredColorScheme(selectedColorScheme)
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
