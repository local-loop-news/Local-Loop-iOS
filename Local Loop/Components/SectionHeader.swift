import SwiftUI

struct LLSectionHeader: View {
    let title: String

    var body: some View {
        Text(title.uppercased())
            .localLoopTextStyle(.caption2, color: .tertiaryLabel)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 24)
            .padding(.bottom, 8)
    }
}

#Preview {
    LLSectionHeader(title: "Top Stories")
}
