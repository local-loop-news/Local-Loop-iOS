import SwiftUI

/// Full-bleed button style for the large primary/secondary actions in the support sheet.
///
/// The height and background live inside the label so the entire filled rectangle is
/// hit-testable. Applying `.frame`/`.background` outside the `Button` leaves only the text
/// tappable, because a button's touch target is its label's bounds.
struct SupportButtonStyle: ButtonStyle {
    enum Variant {
        case filled
        case outlined
    }

    let variant: Variant

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(backgroundFill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(borderColor, lineWidth: variant == .outlined ? 1 : 0)
            )
            .contentShape(.rect)
            .opacity(configuration.isPressed ? 0.85 : 1)
    }

    private var backgroundFill: Color {
        switch variant {
        case .filled:
            return LLColor.accentPrimary
        case .outlined:
            return .clear
        }
    }

    private var borderColor: Color {
        switch variant {
        case .filled:
            return .clear
        case .outlined:
            return LLColor.accentPrimary
        }
    }
}

#Preview("Filled") {
    VStack(spacing: 12) {
        Button("Send Donation") {}
            .buttonStyle(SupportButtonStyle(variant: .filled))

        Button("Send Donation") {}
            .buttonStyle(SupportButtonStyle(variant: .filled))
            .disabled(true)
    }
    .padding(16)
    .background(LLColor.surfaceBase)
}

#Preview("Outlined") {
    VStack(spacing: 12) {
        Button("Restore Subscription") {}
            .buttonStyle(SupportButtonStyle(variant: .outlined))

        Button("Restore Subscription") {}
            .buttonStyle(SupportButtonStyle(variant: .outlined))
            .disabled(true)
    }
    .padding(16)
    .background(LLColor.surfaceBase)
}