import SwiftUI

struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title.uppercased())
            .localLoopTextStyle(.caption2, color: LLColor.textQuaternary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 24)
            .padding(.bottom, 8)
            .hotReloadable()
    }
}

#Preview {
    SectionHeader(title: "Top Stories")
}
