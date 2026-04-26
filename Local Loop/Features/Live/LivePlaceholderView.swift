import SwiftUI

struct LivePlaceholderView: View {
    @Environment(LLAppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(spacing: 12) {
                    Image(systemName: "antenna.radiowaves.left.and.right")
                        .font(.system(size: 30, weight: .regular))
                        .foregroundStyle(LLColor.textTertiary)

                    if appState.weatherAlerts.hasActiveSevereAlert,
                        let activeAlert = appState.weatherAlerts.activeAlert
                    {
                        VStack(spacing: 6) {
                            Text(activeAlert.event)
                                .localLoopTextStyle(.headline, color: LLColor.textPrimary)
                                .multilineTextAlignment(.center)
                            Text(activeAlert.headline)
                                .localLoopTextStyle(.footnote, color: LLColor.textTertiary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(LLColor.surfaceElevated)
                        )
                    }

                    Text("Live severe weather streams will appear here.")
                        .localLoopTextStyle(.body, color: LLColor.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 64)
            }
            .padding(.horizontal, 16)
        }
        .background(LLColor.surfaceBase.ignoresSafeArea())
        .safeAreaInset(edge: .top, spacing: 0) {
            ScreenHeader(title: "Live") {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(LLColor.textTertiary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close live coverage")
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

#Preview {
    NavigationStack {
        LivePlaceholderView()
    }
    .withPreviewAppState()
}
