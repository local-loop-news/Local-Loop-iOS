import SwiftUI

struct SettingsView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "gearshape")
                .font(.system(size: 28, weight: .regular))
                .foregroundStyle(.subheadlineText)

            Text("Settings")
                .localLoopTextStyle(.title, color: .headlineText)

            Text("Settings screen wiring is next.")
                .localLoopTextStyle(.body, color: .bodyText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
        .background(Color.background)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
