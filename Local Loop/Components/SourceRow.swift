import SwiftUI

struct SourceRow: View {
    var sourceName: String
    var sourceID: String
    var sourceKind: String
    @Binding var isEnabled: Bool

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(LLSourceColor.color(for: sourceID))
                .frame(width: 32, height: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(sourceName)
                    .localLoopTextStyle(.sourceName, color: LLColor.textPrimary)

                Text(sourceKind)
                    .localLoopTextStyle(.metaLabel, color: LLColor.textQuaternary)
            }

            Spacer(minLength: 8)

            Toggle("", isOn: $isEnabled)
                .labelsHidden()
                .tint(LLColor.accentSuccess)
        }
        .padding(.vertical, 14)
        .hotReloadable()
    }
}

#Preview {
    @Previewable @State var isEnabled = true
    SourceRow(sourceName: "Source Name", sourceID: "ketv", sourceKind: "TV", isEnabled: $isEnabled)
}
