import SwiftUI

struct SavedPlaceholderView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "bookmark")
                .font(.system(size: 28, weight: .regular))
                .foregroundStyle(.subheadlineText)

            Text("Saved")
                .localLoopTextStyle(.title, color: .headlineText)

            Text("Saved is intentionally hidden in MVP.")
                .localLoopTextStyle(.body, color: .bodyText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
        .background(Color.background)
        .navigationTitle("Saved")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        SavedPlaceholderView()
    }
}
