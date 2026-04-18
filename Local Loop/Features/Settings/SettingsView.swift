import SwiftUI

struct SettingsView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "gearshape")
                .font(.system(size: 28, weight: .regular))
                .foregroundStyle(LLColor.subheadlineText)

            Text("Settings")
                .localLoopTextStyle(.title, color: LLColor.headlineText)

            Text("Settings screen wiring is next.")
                .localLoopTextStyle(.body, color: LLColor.bodyText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
        .background(LLColor.background)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
