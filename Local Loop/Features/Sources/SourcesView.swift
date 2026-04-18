import SwiftUI

struct SourcesView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "dot.radiowaves.left.and.right")
                .font(.system(size: 28, weight: .regular))
                .foregroundStyle(LLColor.subheadlineText)

            Text("Sources")
                .localLoopTextStyle(.title, color: LLColor.headlineText)

            Text("Sources screen wiring is next.")
                .localLoopTextStyle(.body, color: LLColor.bodyText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
        .background(LLColor.background)
        .navigationTitle("Sources")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        SourcesView()
    }
}
