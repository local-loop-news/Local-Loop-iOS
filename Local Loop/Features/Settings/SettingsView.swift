import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel = SettingsViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SectionHeader(title: "Reading")
                    .padding(.horizontal, 20)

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
                .padding(.horizontal, 20)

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
                .padding(.horizontal, 20)

                rowDivider

                SectionHeader(title: "Feed")
                    .padding(.horizontal, 20)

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
                .padding(.horizontal, 20)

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
                .padding(.horizontal, 20)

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
                .padding(.horizontal, 20)

                rowDivider

                SectionHeader(title: "About")
                    .padding(.horizontal, 20)

                SettingsRowDisplay(label: "Version", value: viewModel.appVersionLabel)
                    .padding(.horizontal, 20)
            }
        }
        .background(LLColor.background.ignoresSafeArea())
        .safeAreaInset(edge: .top, spacing: 0) {
            ScreenHeader(title: "Settings") {
                Button(action: {
                    dismiss()
                }, label: {
                    Image(systemName: "xmark.circle")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(LLColor.headlineText)
                })
                .buttonStyle(.plain)
                .accessibilityLabel("Dismiss settings")
            }
        }
        .toolbar(.hidden, for: .navigationBar)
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
            .fill(LLColor.divider)
            .frame(height: 1)
            .padding(.horizontal, 20)
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
