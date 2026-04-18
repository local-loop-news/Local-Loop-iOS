import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    private enum PickerContext {
        case textSize
        case openLinks
        case refreshInterval
    }

    @State private var viewModel = SettingsViewModel()
    @State private var activePicker: PickerContext?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SectionHeader(title: "Appearance")
                    .padding(.horizontal, 20)

                SettingsRowChevron(
                    label: "Text Size",
                    value: viewModel.textSize.title,
                    onTap: {
                        activePicker = .textSize
                    }
                )
                .padding(.horizontal, 20)

                rowDivider

                SectionHeader(title: "Content")
                    .padding(.horizontal, 20)

                SettingsRowChevron(
                    label: "Open Links",
                    value: viewModel.openLinksBehavior.title,
                    onTap: {
                        activePicker = .openLinks
                    }
                )
                .padding(.horizontal, 20)

                rowDivider

                SettingsRowChevron(
                    label: "Refresh Interval",
                    value: viewModel.refreshInterval.title,
                    onTap: {
                        activePicker = .refreshInterval
                    }
                )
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
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: {
                    dismiss()
                }, label: {
                    Image(systemName: "xmark.circle")
                        .foregroundStyle(LLColor.headlineText)
                })
                .accessibilityLabel("Dismiss settings")
            }
        }
        .confirmationDialog(
            "Text Size",
            isPresented: Binding(
                get: { activePicker == .textSize },
                set: { isPresented in
                    if !isPresented { activePicker = nil }
                }
            ),
            titleVisibility: .visible
        ) {
            ForEach(TextSizeOption.allCases) { option in
                Button(option.title) {
                    viewModel.setTextSize(option)
                }
            }

            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog(
            "Open Links",
            isPresented: Binding(
                get: { activePicker == .openLinks },
                set: { isPresented in
                    if !isPresented { activePicker = nil }
                }
            ),
            titleVisibility: .visible
        ) {
            ForEach(LinkOpenBehavior.allCases) { behavior in
                Button(behavior.title) {
                    viewModel.setOpenLinksBehavior(behavior)
                }
            }

            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog(
            "Refresh Interval",
            isPresented: Binding(
                get: { activePicker == .refreshInterval },
                set: { isPresented in
                    if !isPresented { activePicker = nil }
                }
            ),
            titleVisibility: .visible
        ) {
            ForEach(RefreshIntervalOption.allCases) { option in
                Button(option.title) {
                    viewModel.setRefreshInterval(option)
                }
            }

            Button("Cancel", role: .cancel) {}
        }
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
