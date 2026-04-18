import SwiftUI

struct LLNavigationBar: View {
    var source: String
    var onBack: () -> Void
    var onShare: () -> Void

    var body: some View {
        HStack(alignment: .center) {
            Button(action: onBack) {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .regular))

                    Text("Local Loop")
                        .textStyle(.navLabel, color: .tint)
                }
                .foregroundStyle(LLColor.tint)
            }
            .buttonStyle(.plain)

            Spacer(minLength: 8)

            Text(source)
                .textStyle(.caption, color: LLColor.secondaryLabel)

            Spacer(minLength: 8)

            Button(action: onShare) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(LLColor.tint)
            }
            .buttonStyle(.plain)
        }
        .frame(height: 44)
        .padding(.horizontal, 16)
        .background(LLColor.secondarySystemBackground)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(LLColor.separator)
                .frame(height: 1)
        }
    }
}

#Preview {
    LLNavigationBar(source: "source.com", onBack: {}, onShare: {})
}
