import SwiftUI

struct AppRootView: View {
    @AppStorage(LLSettingsKeys.textSize) private var textSizeRawValue = LLTextSizeOption.medium.rawValue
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

            Tab(AppTab.settings.title, systemImage: AppTab.settings.systemImageName, value: AppTab.settings) {
                NavigationStack {
                    SettingsView()
                }
            }
        }
        .dynamicTypeSize(selectedDynamicTypeSize)
    }

    private var selectedDynamicTypeSize: DynamicTypeSize {
        (LLTextSizeOption(rawValue: textSizeRawValue) ?? .medium).dynamicTypeSize
    }
}

#Preview {
    AppRootView()
}
