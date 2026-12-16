import SwiftUI

struct ScreenHeader: View {
    private let title: String
    private let secondaryTitle: String?
    private let trailing: AnyView?
    private let bottom: AnyView?
    
    init(
        title: String
    ) {
        self.title = title
        self.secondaryTitle = nil
        self.trailing = nil
        self.bottom = nil
    }
    
    init(
        title: String,
        secondaryTitle: String? = nil
    ) {
        self.title = title
        self.secondaryTitle = secondaryTitle
        self.trailing = nil
        self.bottom = nil
    }

    init<Trailing: View>(
        title: String,
        secondaryTitle: String? = nil,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.title = title
        self.secondaryTitle = secondaryTitle
        self.trailing = AnyView(trailing())
        self.bottom = nil
    }

    init<Trailing: View, Bottom: View>(
        title: String,
        secondaryTitle: String? = nil,
        @ViewBuilder trailing: () -> Trailing,
        @ViewBuilder bottom: () -> Bottom
    ) {
        self.title = title
        self.secondaryTitle = secondaryTitle
        self.trailing = AnyView(trailing())
        self.bottom = AnyView(bottom())
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .trailing) {
                    Text(title)
                        .localLoopTextStyle(.title, color: LLColor.textPrimary)

                    if let secondaryTitle {
                        Text(secondaryTitle)
                            .localLoopTextStyle(.title, color: LLColor.textTertiary)
                            .offset(y: -12)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Spacer(minLength: 12)

                if let trailing {
                    trailing
                }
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
        .hotReloadable()
    }
}

#Preview("Default") {
    ScreenHeader(title: "Sources")
}

#Preview("With Secondary Title") {
    ScreenHeader(title: "Local Loop", secondaryTitle: "Omaha")
}

#Preview("With Trailing Button") {
    ScreenHeader(title: "Local Loop", secondaryTitle: "Tulsa") {
        Text("Button")
    }
}

#Preview("With Bottom Content") {
    ScreenHeader(title: "Local Loop", secondaryTitle: "Omaha") {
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
