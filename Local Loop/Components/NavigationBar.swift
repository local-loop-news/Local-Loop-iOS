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
                        .localLoopTextStyle(.navLabel, color: .primary)
                }
                .foregroundStyle(.primary)
            }
            .buttonStyle(.plain)

            Spacer(minLength: 8)

            Text(source)
                .localLoopTextStyle(.caption, color: .subheadlineText)

            Spacer(minLength: 8)

            Button(action: onShare) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(.primary)
            }
            .buttonStyle(.plain)
        }
        .frame(height: 44)
        .padding(.horizontal, 16)
        .background(.secondarySystemBackground)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.divider)
                .frame(height: 1)
        }
    }
}

#Preview {
    NavigationBar(source: "source.com", onBack: {}, onShare: {})
}
