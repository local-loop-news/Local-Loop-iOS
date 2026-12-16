import SwiftUI

struct SavedPlaceholderView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "bookmark")
                .font(.system(size: 28, weight: .regular))
                .foregroundStyle(LLColor.textTertiary)

            Text("Saved")
                .localLoopTextStyle(.title, color: LLColor.textPrimary)

            Text("Saved is intentionally hidden in MVP.")
                .localLoopTextStyle(.body, color: LLColor.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
        .background(LLColor.surfaceBase)
        .navigationTitle("Saved")
        .navigationBarTitleDisplayMode(.inline)
        .hotReloadable()
    }
}

#Preview {
    NavigationStack {
        SavedPlaceholderView()
    }
}
