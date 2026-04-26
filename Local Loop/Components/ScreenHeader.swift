import SwiftUI

struct ScreenHeader: View {
    private let title: String
    private let secondaryTitle: String?
    private let trailing: AnyView
    private let bottom: AnyView?

    init(
        title: String,
        secondaryTitle: String? = nil,
        @ViewBuilder trailing: () -> some View
    ) {
        self.title = title
        self.secondaryTitle = secondaryTitle
        self.trailing = AnyView(trailing())
        self.bottom = nil
    }

    init(
        title: String,
        secondaryTitle: String? = nil,
        @ViewBuilder trailing: () -> some View,
        @ViewBuilder bottom: () -> some View
    ) {
        self.title = title
        self.secondaryTitle = secondaryTitle
        self.trailing = AnyView(trailing())
        self.bottom = AnyView(bottom())
    }

    var body: some View {
        VStack(spacing: bottom == nil ? 0 : 12) {
            HStack {
                Text(title)
                    .localLoopTextStyle(.title, color: LLColor.textPrimary)

                if let secondaryTitle {
                    Text(secondaryTitle)
                        .localLoopTextStyle(.title, color: LLColor.textTertiary)
                }

                Spacer(minLength: 12)
                trailing
            }

            if let bottom {
                bottom
            }
        }
        .padding(.top, 8)
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LLColor.surfaceBase)
    }
}

#Preview("Default") {
    ScreenHeader(title: "Sources") {
        Image(systemName: "gearshape")
            .font(.system(size: 18, weight: .medium))
            .foregroundStyle(LLColor.textTertiary)
    }
}

#Preview("With Secondary Title") {
    ScreenHeader(title: "Local Loop", secondaryTitle: "| Omaha") {
        Image(systemName: "gearshape")
            .font(.system(size: 18, weight: .medium))
            .foregroundStyle(LLColor.textTertiary)
    }
}

#Preview("With Bottom Content") {
    ScreenHeader(title: "Local Loop", secondaryTitle: "| Omaha") {
        Image(systemName: "gearshape")
            .font(.system(size: 18, weight: .medium))
            .foregroundStyle(LLColor.textTertiary)
    } bottom: {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Text("Top")
                Text("Latest")
                Text("Sports")
            }
        }
    }
}
