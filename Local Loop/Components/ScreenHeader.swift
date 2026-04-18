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
                    .localLoopTextStyle(.title, color: LLColor.headlineText)

                if let secondaryTitle {
                    Text(secondaryTitle)
                        .localLoopTextStyle(.title, color: LLColor.subheadlineText)
                }

                Spacer(minLength: 12)
                trailing
            }

            if let bottom {
                bottom
            }
        }
        .padding(.top, 8)
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LLColor.background)
    }
}

#Preview("Default") {
    ScreenHeader(title: "Sources") {
        Image(systemName: "gearshape")
            .font(.system(size: 18, weight: .medium))
            .foregroundStyle(LLColor.subheadlineText)
    }
}

#Preview("With Secondary Title") {
    ScreenHeader(title: "Local Loop", secondaryTitle: "| Omaha") {
        Image(systemName: "gearshape")
            .font(.system(size: 18, weight: .medium))
            .foregroundStyle(LLColor.subheadlineText)
    }
}

#Preview("With Bottom Content") {
    ScreenHeader(title: "Local Loop", secondaryTitle: "| Omaha") {
        Image(systemName: "gearshape")
            .font(.system(size: 18, weight: .medium))
            .foregroundStyle(LLColor.subheadlineText)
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

