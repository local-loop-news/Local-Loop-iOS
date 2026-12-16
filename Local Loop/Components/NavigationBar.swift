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
                        .localLoopTextStyle(.navLabel, color: LLColor.accentPrimary)
                }
                .foregroundStyle(LLColor.accentPrimary)
            }
            .buttonStyle(.plain)

            Spacer(minLength: 8)

            Text(source)
                .localLoopTextStyle(.caption, color: LLColor.textTertiary)

            Spacer(minLength: 8)

            Button(action: onShare) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(LLColor.accentPrimary)
            }
            .buttonStyle(.plain)
        }
        .frame(height: 44)
        .padding(.horizontal, 16)
        .background(LLColor.surfaceSecondary)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(LLColor.borderSubtle)
                .frame(height: 1)
        }
        .hotReloadable()
    }
}

#Preview {
    NavigationBar(source: "source.com", onBack: {}, onShare: {})
}
