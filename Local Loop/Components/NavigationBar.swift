import SwiftUI

struct NavigationBar: View {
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
                        .localLoopTextStyle(.navLabel, color: LLColor.primaryAccent)
                }
                .foregroundStyle(LLColor.primaryAccent)
            }
            .buttonStyle(.plain)

            Spacer(minLength: 8)

            Text(source)
                .localLoopTextStyle(.caption, color: LLColor.subheadlineText)

            Spacer(minLength: 8)

            Button(action: onShare) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(LLColor.primaryAccent)
            }
            .buttonStyle(.plain)
        }
        .frame(height: 44)
        .padding(.horizontal, 16)
        .background(LLColor.secondarySystemBackground)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(LLColor.divider)
                .frame(height: 1)
        }
    }
}

#Preview {
    NavigationBar(source: "source.com", onBack: {}, onShare: {})
}
