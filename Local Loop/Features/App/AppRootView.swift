import SwiftUI

struct AppRootView: View {
    @State private var selectedTab: AppTab = .feed

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                FeedView()
            }
            .tabItem {
                Label(AppTab.feed.title, systemImage: AppTab.feed.systemImageName)
            }
            .tag(AppTab.feed)

            NavigationStack {
                SourcesView()
            }
            .tabItem {
                Label(AppTab.sources.title, systemImage: AppTab.sources.systemImageName)
            }
            .tag(AppTab.sources)

            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Label(AppTab.settings.title, systemImage: AppTab.settings.systemImageName)
            }
            .tag(AppTab.settings)
        }
    }
}

#Preview {
    AppRootView()
}
