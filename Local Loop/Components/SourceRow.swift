import SwiftUI

struct SourceRow: View {
    var sourceName: String
    var sourceKind: String
    @Binding var isEnabled: Bool

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(.systemFill)
                .frame(width: 32, height: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(sourceName)
                    .localLoopTextStyle(.sourceName, color: .headlineText)

                Text(sourceKind)
                    .localLoopTextStyle(.metaLabel, color: .tertiaryLabel)
            }

            Spacer(minLength: 8)

            Toggle("", isOn: $isEnabled)
                .labelsHidden()
                .tint(.systemGreen)
        }
        .padding(.vertical, 14)
    }
}

#Preview {
    @Previewable @State var isEnabled = true
    SourceRow(sourceName: "Source Name", sourceKind: "TV", isEnabled: $isEnabled)
}
