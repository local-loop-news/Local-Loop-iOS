import SwiftUI

#if DEBUG
struct DebugMenuView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @AppStorage(SettingsKeys.debugEnvironment) private var debugEnvironmentRaw = DebugEnvironmentOption.local.rawValue
    @AppStorage(SettingsKeys.debugForceWeatherAlert) private var debugForceWeatherAlert = false
    @AppStorage(SettingsKeys.hasCompletedOnboarding) private var hasCompletedOnboarding = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    SectionHeader(title: "Environment")
                        .padding(.horizontal, 20)

                    SettingsSegmentedRow(label: "Backend") {
                        Picker("Backend", selection: debugEnvironmentBinding) {
                            Text(DebugEnvironmentOption.local.title).tag(DebugEnvironmentOption.local)
                            Text(DebugEnvironmentOption.mock.title).tag(DebugEnvironmentOption.mock)
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(.horizontal, 20)

                    Rectangle()
                        .fill(LLColor.borderSubtle)
                        .frame(height: 1)
                        .padding(.horizontal, 20)

                    SectionHeader(title: "Weather Alerts")
                        .padding(.horizontal, 20)

                    SettingsRowToggle(label: "Force Severe Alert", isOn: $debugForceWeatherAlert)
                        .padding(.horizontal, 20)

                    Rectangle()
                        .fill(LLColor.borderSubtle)
                        .frame(height: 1)
                        .padding(.horizontal, 20)

                    SectionHeader(title: "Onboarding")
                        .padding(.horizontal, 20)

                    SettingsRowToggle(label: "Show Onboarding Again", isOn: showOnboardingAgainBinding)
                        .padding(.horizontal, 20)

                    Rectangle()
                        .fill(LLColor.borderSubtle)
                        .frame(height: 1)
                        .padding(.horizontal, 20)
                }
            }
            .background(LLColor.surfaceBase.ignoresSafeArea())
            .navigationTitle("Debug Menu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .onChange(of: debugForceWeatherAlert) {
                Task {
                    await appState.weatherAlerts.refresh(
                        marketID: appState.market.currentMarket.id,
                        trigger: .appForegroundResume
                    )
                }
            }
        }
        .hotReloadable()
    }

    private var debugEnvironmentBinding: Binding<DebugEnvironmentOption> {
        Binding(
            get: { DebugEnvironmentOption(rawValue: debugEnvironmentRaw) ?? .local },
            set: { option in
                debugEnvironmentRaw = option.rawValue
            }
        )
    }

    private var showOnboardingAgainBinding: Binding<Bool> {
        Binding(
            get: { hasCompletedOnboarding == false },
            set: { shouldShowOnboardingAgain in
                hasCompletedOnboarding = shouldShowOnboardingAgain == false
            }
        )
    }
}

#Preview {
    DebugMenuView()
        .withPreviewAppState()
}
#endif
