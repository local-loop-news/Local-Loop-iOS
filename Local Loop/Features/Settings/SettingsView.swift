import SwiftUI

struct SettingsView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel = SettingsViewModel()
    @State private var isShowingSupportSheet = false
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SectionHeader(title: "Reading")

                SettingsSegmentedRow(label: "Appearance") {
                    Picker("Appearance", selection: appearanceBinding) {
                        Text(AppearanceOption.system.title)
                            .tag(AppearanceOption.system)
                        Text(AppearanceOption.light.title)
                            .tag(AppearanceOption.light)
                        Text(AppearanceOption.dark.title)
                            .tag(AppearanceOption.dark)
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel("Appearance")
                }

                rowDivider
                
                SettingsSegmentedRow(label: "Text Size") {
                    Picker("Text Size", selection: textSizeBinding) {
                        ForEach(TextSizeOption.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel("Text size")
                }

                rowDivider

                SectionHeader(title: "Feed")

                SettingsSegmentedRow(label: "Open Links") {
                    Picker("Open Links", selection: openLinksBinding) {
                        Text(LinkOpenBehavior.inAppBrowser.segmentedTitle)
                            .tag(LinkOpenBehavior.inAppBrowser)
                        Text(LinkOpenBehavior.externalBrowser.segmentedTitle)
                            .tag(LinkOpenBehavior.externalBrowser)
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel("Open links")
                }

                rowDivider

                SettingsSegmentedRow(label: "Refresh Interval") {
                    Picker("Refresh Interval", selection: refreshIntervalBinding) {
                        ForEach(RefreshIntervalOption.allCases) { option in
                            Text(option.shortTitle).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel("Refresh interval")
                }

                rowDivider

                SettingsRowToggle(
                    label: "Show Images",
                    isOn: Binding(
                        get: { viewModel.showImages },
                        set: { isOn in
                            viewModel.setShowImages(isOn)
                        }
                    )
                )
                                 
                supportCard
                    .padding(.vertical, 24)
                
                SettingsRowDisplay(label: "Version", value: viewModel.appVersionLabel)
            }
            .padding(.horizontal, 16)
        }
        .background(LLColor.surfaceBase.ignoresSafeArea())
        .safeAreaInset(edge: .top, spacing: 0) {
            ScreenHeader(title: "Settings") {
                EmptyView()
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $isShowingSupportSheet) {
            SupportSheetView(supportStore: supportStore)
        }
        .task {
            await supportStore.loadProducts()
            await supportStore.refreshSubscriptionStatus()
            trackSupportCTAView()
        }
        .onChange(of: supportStore.hasActiveSubscription) {
            trackSupportCTAView()
        }
        .onChange(of: scenePhase) {
            if scenePhase == .active {
                Task {
                    await supportStore.refreshSubscriptionStatus()
                }
            }
        }
        .hotReloadable()
    }

    private var supportCard: some View {
        if supportStore.hasActiveSubscription {
            CallToActionCard(
                title: "Thank you for supporting Local Loop",
                message: "Your subscription helps keep Local Loop ad-free and community-focused for everyone.",
                buttonTitle: "Manage Subscription",
                buttonSystemImage: "person.crop.circle.badge.checkmark",
                buttonAccessibilityHint: "Opens App Store subscription management",
                action: {
                    viewModel.trackSupportCTATapped(state: "subscribed", action: "manage_subscription")
                    if let manageURL = URL(string: "https://apps.apple.com/account/subscriptions") {
                        openURL(manageURL)
                    }
                }
            )
        } else {
            CallToActionCard(
                action: {
                    viewModel.trackSupportCTATapped(state: "not_subscribed", action: "open_support_sheet")
                    isShowingSupportSheet = true
                }
            )
        }
    }

    private func trackSupportCTAView() {
        let state = supportStore.hasActiveSubscription ? "subscribed" : "not_subscribed"
        viewModel.trackSupportCTAViewed(state: state)
    }

    private var textSizeBinding: Binding<TextSizeOption> {
        Binding(
            get: { viewModel.textSize },
            set: { option in
                viewModel.setTextSize(option)
            }
        )
    }

    private var openLinksBinding: Binding<LinkOpenBehavior> {
        Binding(
            get: { viewModel.openLinksBehavior },
            set: { behavior in
                viewModel.setOpenLinksBehavior(behavior)
            }
        )
    }

    private var appearanceBinding: Binding<AppearanceOption> {
        Binding(
            get: { viewModel.appearance },
            set: { option in
                viewModel.setAppearance(option)
            }
        )
    }

    private var refreshIntervalBinding: Binding<RefreshIntervalOption> {
        Binding(
            get: { viewModel.refreshInterval },
            set: { option in
                viewModel.setRefreshInterval(option)
            }
        )
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(LLColor.borderSubtle)
            .frame(height: 1)
    }

    private var supportStore: SupportStore {
        appState.support
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
    .withPreviewAppState()
}
