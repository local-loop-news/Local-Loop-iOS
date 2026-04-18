import SwiftUI

struct SavedPlaceholderView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "bookmark")
                .font(.system(size: 28, weight: .regular))
                .foregroundStyle(LLColor.subheadlineText)

            Text("Saved")
                .localLoopTextStyle(.title, color: LLColor.headlineText)

            Text("Saved is intentionally hidden in MVP.")
                .localLoopTextStyle(.body, color: LLColor.bodyText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
        .background(LLColor.background)
        .navigationTitle("Saved")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        SavedPlaceholderView()
    }
}
