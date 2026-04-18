import SwiftUI

struct SourcesView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "dot.radiowaves.left.and.right")
                .font(.system(size: 28, weight: .regular))
                .foregroundStyle(.subheadlineText)

            Text("Sources")
                .localLoopTextStyle(.title, color: .headlineText)

            Text("Sources screen wiring is next.")
                .localLoopTextStyle(.body, color: .bodyText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
        .background(Color.background)
        .navigationTitle("Sources")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        SourcesView()
    }
}
