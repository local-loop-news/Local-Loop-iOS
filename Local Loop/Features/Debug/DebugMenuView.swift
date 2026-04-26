import SwiftUI

#if DEBUG
struct DebugMenuView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(SettingsKeys.debugEnvironment) private var debugEnvironmentRaw = DebugEnvironmentOption.local.rawValue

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
        }
    }

    private var debugEnvironmentBinding: Binding<DebugEnvironmentOption> {
        Binding(
            get: { DebugEnvironmentOption(rawValue: debugEnvironmentRaw) ?? .local },
            set: { option in
                debugEnvironmentRaw = option.rawValue
            }
        )
    }
}

#Preview {
    DebugMenuView()
}
#endif
